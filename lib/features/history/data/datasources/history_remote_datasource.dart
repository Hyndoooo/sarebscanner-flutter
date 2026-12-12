import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../analysis/data/models/analysis_model.dart';
import '../../domain/entities/exported_file.dart';
import '../../domain/entities/history_filter.dart';
import '../models/history_summary_model.dart';
import '../../../analysis/domain/entities/grade_label.dart';

abstract class HistoryRemoteDataSource {
  Future<List<AnalysisModel>> getHistory(HistoryFilter filter);
  Future<HistorySummaryModel> getSummary();
  Future<ExportedFile> exportMonth(DateTime month, {required bool asPdf});
}

class HistoryRemoteDataSourceImpl implements HistoryRemoteDataSource {
  final Dio dio;

  HistoryRemoteDataSourceImpl(this.dio);

  @override
  Future<List<AnalysisModel>> getHistory(HistoryFilter filter) async {
    try {
      final query = filter.query.trim();

      final response = await dio.get(
        ApiConstants.analyses,
        queryParameters: {
          'status': 'done',
          'skip': filter.skip,
          'limit': filter.limit,
          if (filter.grade != null) 'grade': filter.grade!.label,
          if (query.isNotEmpty) 'q': query,
        },
      );

      final data = response.data;

      if (data is! List) {
        throw const ServerException('Format data riwayat tidak valid');
      }

      return data
          .whereType<Map>()
          .map((e) => AnalysisModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<HistorySummaryModel> getSummary() async {
    try {
      final response = await dio.get(ApiConstants.analysesSummary);
      final data = response.data;

      if (data is! Map) {
        throw const ServerException('Format ringkasan riwayat tidak valid');
      }

      return HistorySummaryModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<ExportedFile> exportMonth(
    DateTime month, {
    required bool asPdf,
  }) async {
    const period = 'semua';
    final extension = asPdf ? 'pdf' : 'csv';
    final exportDate = month.toLocal();
    final exportDateTag =
        '${exportDate.year}-${exportDate.month.toString().padLeft(2, '0')}-${exportDate.day.toString().padLeft(2, '0')}';
    final name = 'riwayat-sarebscanner-$period-$exportDateTag.$extension';

    try {
      final analyses = await _fetchAllHistory();
      if (analyses.isEmpty) {
        throw const ServerException(
            'Belum ada riwayat analisis untuk diekspor');
      }

      final orderedAnalyses = [...analyses]
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final periodLabel = _historyPeriodLabel(
        orderedAnalyses,
        exportDate,
      );
      final outputBytes = asPdf
          ? await _createPdf(orderedAnalyses, periodLabel)
          : await _createCsv(orderedAnalyses);

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$name');

      await file.writeAsBytes(outputBytes, flush: true);

      return ExportedFile(
        path: file.path,
        name: name,
      );
    } on DioException catch (e) {
      debugPrint('========== EXPORT ERROR ==========');
      debugPrint('STATUS: ${e.response?.statusCode}');
      debugPrint('REQUEST: ${e.requestOptions.uri}');
      debugPrint('RESPONSE: ${_decodeResponse(e.response?.data)}');
      debugPrint('==================================');

      throw _mapExportError(e);
    } on ServerException {
      rethrow;
    } on FormatException catch (e) {
      throw ServerException('Format berkas rekap tidak valid: $e');
    } on FileSystemException catch (e) {
      throw ServerException('Berkas rekap tidak dapat disimpan: ${e.message}');
    } catch (e) {
      debugPrint('Unexpected export error: $e');
      throw ServerException('Gagal memproses berkas rekap: $e');
    }
  }

  Future<List<AnalysisModel>> _fetchAllHistory() async {
    const pageSize = 100;
    var skip = 0;
    final analyses = <AnalysisModel>[];
    final knownIds = <String>{};

    while (true) {
      final response = await dio.get(
        ApiConstants.analyses,
        queryParameters: {
          'status': 'done',
          'skip': skip,
          'limit': pageSize,
        },
      );

      final data = response.data;
      if (data is! List) {
        throw const ServerException('Format data riwayat tidak valid');
      }

      final page = data
          .whereType<Map>()
          .map(
              (item) => AnalysisModel.fromJson(Map<String, dynamic>.from(item)))
          .where((item) => knownIds.add(item.id))
          .toList();

      analyses.addAll(page);
      if (data.length < pageSize) break;
      skip += data.length;
    }

    return analyses;
  }

  Future<List<int>> _createCsv(List<AnalysisModel> analyses) async {
    final rows = <List<dynamic>>[
      [
        'Kode Sampel',
        'Varietas',
        'Mutu',
        'Utuh (%)',
        'Patah (%)',
        'Rusak (%)',
        'Keyakinan (%)',
        'Tanggal',
      ],
      for (final analysis in analyses)
        [
          analysis.sampleCode,
          analysis.variety ?? '',
          analysis.grade?.label ?? '',
          analysis.wholePct?.toStringAsFixed(1) ?? '',
          analysis.brokenPct?.toStringAsFixed(1) ?? '',
          analysis.defectPct?.toStringAsFixed(1) ?? '',
          analysis.confidence?.toStringAsFixed(1) ?? '',
          _formatDate(analysis.createdAt),
        ],
    ];

    final csv = const ListToCsvConverter().convert(rows);
    return utf8.encode('\uFEFF$csv');
  }

  Future<List<int>> _createPdf(
    List<AnalysisModel> analyses,
    String period,
  ) async {
    try {
      final headers = <String>[
        'Kode Sampel',
        'Varietas',
        'Mutu',
        'Utuh',
        'Patah',
        'Rusak',
        'Akurasi',
        'Tanggal',
      ];
      final dataRows = analyses
          .map((analysis) => <String>[
                analysis.sampleCode,
                analysis.variety ?? '-',
                analysis.grade?.label ?? '-',
                analysis.wholePct?.toStringAsFixed(1) ?? '-',
                analysis.brokenPct?.toStringAsFixed(1) ?? '-',
                analysis.defectPct?.toStringAsFixed(1) ?? '-',
                analysis.confidence?.toStringAsFixed(1) ?? '-',
                _formatDate(analysis.createdAt),
              ])
          .toList();

      final fontData = await rootBundle.load('assets/fonts/NotoSans.ttf');
      final unicodeFont = pw.Font.ttf(fontData);
      final theme = pw.ThemeData.withFont(
        base: unicodeFont,
        bold: unicodeFont,
      );
      final document = pw.Document();

      final normalisedRows = dataRows
          .map(
            (row) => List<String>.generate(
              headers.length,
              (i) {
                if (i >= row.length) return '';
                final value = row[i].toString().replaceAll('\r', ' ').trim();
                return value.length > 120
                    ? '${value.substring(0, 117)}...'
                    : value;
              },
            ),
          )
          .toList();

      if (normalisedRows.isEmpty) {
        throw const ServerException(
          'Tidak ada data untuk dibuat menjadi PDF',
        );
      }

      const rowsPerPage = 20;
      for (var start = 0; start < normalisedRows.length; start += rowsPerPage) {
        final end = start + rowsPerPage < normalisedRows.length
            ? start + rowsPerPage
            : normalisedRows.length;

        document.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4.landscape,
            margin: const pw.EdgeInsets.all(28),
            theme: theme,
            build: (context) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Rekap Riwayat Analisis SarebScanner',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text('Periode: $period'),
                pw.Text(
                  'Halaman ${start ~/ rowsPerPage + 1}',
                  style: const pw.TextStyle(fontSize: 8),
                ),
                pw.SizedBox(height: 10),
                pw.TableHelper.fromTextArray(
                  headers: headers,
                  data: normalisedRows.sublist(start, end),
                  headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                    fontSize: 8,
                  ),
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.blueGrey800,
                  ),
                  cellStyle: const pw.TextStyle(fontSize: 7),
                  cellAlignment: pw.Alignment.centerLeft,
                  cellPadding: const pw.EdgeInsets.all(5),
                  border: pw.TableBorder.all(
                    color: PdfColors.grey400,
                    width: 0.4,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Jumlah analisis: ${dataRows.length}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
            ),
          ),
        );
      }

      return await document.save();
    } on ServerException {
      rethrow;
    } catch (e) {
      debugPrint('PDF creation error: $e');
      throw ServerException('Gagal membuat berkas PDF: $e');
    }
  }

  String _historyPeriodLabel(
    List<AnalysisModel> analyses,
    DateTime exportDate,
  ) {
    final oldest = analyses.first.createdAt.toLocal();
    final newest = analyses.last.createdAt.toLocal();
    final oldestDate = _formatDateLong(oldest);
    final newestDate = _formatDateLong(newest);

    if (oldestDate == newestDate) {
      return 'Semua Riwayat - $oldestDate '
          '(dieksport ${_formatDateLong(exportDate)})';
    }

    return 'Semua Riwayat - $oldestDate s.d. $newestDate '
        '(dieksport ${_formatDateLong(exportDate)})';
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(local.day)}-${twoDigits(local.month)}-${local.year} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }

  String _formatDateLong(DateTime date) {
    const months = <String>[
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final local = date.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  String _decodeResponse(dynamic data) {
    if (data == null) return 'Tidak ada response';

    try {
      if (data is List<int>) {
        return utf8.decode(data, allowMalformed: true);
      }

      if (data is Map || data is List) {
        return jsonEncode(data);
      }

      return data.toString();
    } catch (e) {
      return 'Gagal membaca response: $e';
    }
  }

  Exception _mapExportError(DioException e) {
    final responseText = _decodeResponse(e.response?.data);

    try {
      final decoded = jsonDecode(responseText);

      if (decoded is Map && decoded['detail'] != null) {
        final detail = decoded['detail'];

        if (detail is String) {
          return ServerException(
            detail,
            statusCode: e.response?.statusCode,
          );
        }

        if (detail is List) {
          final messages = detail.map((item) {
            if (item is Map) {
              final location = item['loc'];
              final message = item['msg'];

              return '${location ?? 'Field'}: ${message ?? item}';
            }

            return item.toString();
          }).join('\n');

          return ServerException(
            messages,
            statusCode: e.response?.statusCode,
          );
        }
      }
    } catch (_) {
      // Response bukan JSON.
    }

    return ServerException(
      responseText.isNotEmpty
          ? responseText
          : 'Gagal mengekspor riwayat analisis.',
      statusCode: e.response?.statusCode,
    );
  }
}
