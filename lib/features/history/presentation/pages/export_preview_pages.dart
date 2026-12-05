import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/download_service.dart';
import '../../domain/entities/exported_file.dart';

class CsvPreviewPage extends StatefulWidget {
  final ExportedFile file;

  const CsvPreviewPage({required this.file, super.key});

  @override
  State<CsvPreviewPage> createState() => _CsvPreviewPageState();
}

class _CsvPreviewPageState extends State<CsvPreviewPage> {
  late final Future<List<List<dynamic>>> _rows = _readCsv();
  bool _sharing = false;
  bool _downloading = false;

  Future<List<List<dynamic>>> _readCsv() async {
    final bytes = await File(widget.file.path).readAsBytes();
    final text =
        utf8.decode(bytes, allowMalformed: true).replaceFirst('\uFEFF', '');
    return const CsvToListConverter(
      shouldParseNumbers: false,
      eol: '\n',
    ).convert(text);
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(widget.file.path, name: widget.file.name)],
          subject: 'Rekap Riwayat SarebScanner',
          text: 'Rekap riwayat analisis SarebScanner',
        ),
      );
    } catch (error) {
      if (mounted) _showError('File CSV gagal dibagikan: $error');
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);
    try {
      await DownloadService.saveToDownloads(
        sourcePath: widget.file.path,
        fileName: widget.file.name,
        mimeType: 'text/csv',
      );
      if (!mounted) return;
      _showMessage('File berhasil disimpan ke folder Download');
    } catch (error) {
      if (mounted) _showError('CSV gagal disimpan: $error');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preview CSV')),
      body: FutureBuilder<List<List<dynamic>>>(
        future: _rows,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _PreviewError(
              message: 'CSV gagal diproses: ${snapshot.error}',
            );
          }
          final rows = snapshot.data ?? const <List<dynamic>>[];
          if (rows.isEmpty) {
            return const _PreviewError(message: 'CSV tidak memiliki data.');
          }

          final headers = rows.first;
          final data = rows.skip(1).toList();
          return Column(
            children: [
              _FileInfo(file: widget.file, format: 'CSV'),
              Expanded(
                child: Scrollbar(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: DataTable(
                        headingRowColor: WidgetStatePropertyAll(
                          Theme.of(context).colorScheme.primaryContainer,
                        ),
                        columns: [
                          for (final header in headers)
                            DataColumn(
                              label: Text(
                                header.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                        rows: [
                          for (final row in data)
                            DataRow(
                              cells: [
                                for (var i = 0; i < headers.length; i++)
                                  DataCell(Text(
                                    i < row.length ? row[i].toString() : '',
                                  )),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _ActionBar(
        sharing: _sharing,
        downloading: _downloading,
        onShare: _share,
        onDownload: _download,
      ),
    );
  }
}

class PdfPreviewPage extends StatefulWidget {
  final ExportedFile file;

  const PdfPreviewPage({required this.file, super.key});

  @override
  State<PdfPreviewPage> createState() => _PdfPreviewPageState();
}

class _PdfPreviewPageState extends State<PdfPreviewPage> {
  late final PdfControllerPinch _controller = PdfControllerPinch(
    document: PdfDocument.openFile(widget.file.path),
  );
  bool _sharing = false;
  bool _downloading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(widget.file.path, name: widget.file.name)],
          subject: 'Rekap Riwayat SarebScanner',
          text: 'Rekap riwayat analisis SarebScanner',
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('File PDF gagal dibagikan: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);
    try {
      await DownloadService.saveToDownloads(
        sourcePath: widget.file.path,
        fileName: widget.file.name,
        mimeType: 'application/pdf',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text('File berhasil disimpan ke folder Download'),
        ));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('PDF gagal disimpan: $error')));
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preview PDF')),
      body: Column(
        children: [
          _FileInfo(file: widget.file, format: 'PDF'),
          Expanded(
            child: PdfViewPinch(
              controller: _controller,
              builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
                options: const DefaultBuilderOptions(),
                documentLoaderBuilder: (_) => const Center(
                  child: CircularProgressIndicator(),
                ),
                errorBuilder: (_, error) => _PdfError(error: error),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _ActionBar(
        sharing: _sharing,
        downloading: _downloading,
        onShare: _share,
        onDownload: _download,
      ),
    );
  }
}

class _FileInfo extends StatelessWidget {
  final ExportedFile file;
  final String format;

  const _FileInfo({required this.file, required this.format});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(
              alpha: 0.45,
            ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(format == 'PDF' ? Icons.picture_as_pdf : Icons.table_chart,
              color: AppTheme.blue),
          const SizedBox(width: 10),
          Expanded(
            child:
                Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          Text(format, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  final bool sharing;
  final bool downloading;
  final VoidCallback onShare;
  final VoidCallback onDownload;

  const _ActionBar({
    required this.sharing,
    required this.downloading,
    required this.onShare,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: sharing || downloading ? null : onShare,
                icon: sharing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share_outlined),
                label: Text(sharing ? 'Membagikan...' : 'Share'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: sharing || downloading ? null : onDownload,
                icon: downloading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download_outlined),
                label: Text(downloading ? 'Menyimpan...' : 'Download'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewError extends StatelessWidget {
  final String message;

  const _PreviewError({required this.message});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      );
}

class _PdfError extends StatelessWidget {
  final Object error;

  const _PdfError({required this.error});

  @override
  Widget build(BuildContext context) => _PreviewError(
        message: 'PDF gagal ditampilkan: $error',
      );
}
