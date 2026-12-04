import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/grade_colors.dart';
import '../../../analysis/domain/entities/analysis.dart';
import '../../../analysis/domain/entities/grade_label.dart';
import '../bloc/batch_bloc.dart';

class BatchPage extends StatelessWidget {
  const BatchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BatchBloc>(),
      child: const _BatchView(),
    );
  }
}

class _BatchView extends StatefulWidget {
  const _BatchView();

  @override
  State<_BatchView> createState() => _BatchViewState();
}

class _BatchViewState extends State<_BatchView> {
  final _name = TextEditingController();
  final _picker = ImagePicker();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final bloc = context.read<BatchBloc>();

    final picked = await _picker.pickMultiImage(
      imageQuality: 90,
      limit: kMaxBatchFiles,
    );

    if (picked.isNotEmpty) {
      bloc.add(BatchFilesAdded(picked.map((x) => File(x.path)).toList()));
    }
  }

  Future<bool> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari batch?'),
        content: const Text(
          'Gambar yang belum terkirim tidak akan dianalisis. '
          'Yang sudah terkirim tetap diproses dan masuk ke Riwayat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tetap di sini'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BatchBloc, BatchState>(
      listenWhen: (p, c) => c.message != null && c.message != p.message,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.message!)));
      },
      builder: (context, state) {
        final running = state.phase == BatchPhase.running;

        return PopScope(
          canPop: !running,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final nav = GoRouter.of(context);
            if (await _confirmLeave()) nav.pop();
          },
          child: Scaffold(
            appBar: AppBar(title: const Text('Analisis Batch')),
            body: state.phase == BatchPhase.idle
                ? _buildSetup(context, state)
                : _buildProgress(context, state),
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------ persiapan

  Widget _buildSetup(BuildContext context, BatchState state) {
    final count = state.files.length;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Analisis beberapa sampel sekaligus',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Pilih beberapa foto beras untuk diproses sebagai satu lot. '
          'Tiap foto dianalisis sendiri, lalu hasilnya dirangkum.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _name,
          maxLength: 100,
          decoration: const InputDecoration(
            labelText: 'Nama batch (opsional)',
            hintText: 'Contoh: Lot Gudang A',
            counterText: '',
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: count >= kMaxBatchFiles ? null : _pick,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(
            count == 0
                ? 'Pilih Gambar'
                : 'Tambah Gambar ($count/$kMaxBatchFiles)',
          ),
        ),
        const SizedBox(height: 14),
        if (count == 0)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(Icons.collections_outlined,
                    size: 48, color: AppTheme.blue),
                SizedBox(height: 10),
                Text('Belum ada gambar dipilih'),
                SizedBox(height: 4),
                Text(
                  'Maksimal $kMaxBatchFiles gambar per batch',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: count,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, i) => Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    state.files[i].file,
                    fit: BoxFit.cover,
                    cacheWidth: 300,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFE8EAF0),
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: InkWell(
                    onTap: () =>
                        context.read<BatchBloc>().add(BatchFileRemoved(i)),
                    child: const CircleAvatar(
                      radius: 11,
                      backgroundColor: Colors.black54,
                      child: Icon(Icons.close, size: 14, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 22),
        ElevatedButton(
          onPressed: count == 0
              ? null
              : () => context.read<BatchBloc>().add(BatchStarted(_name.text)),
          child:
              Text(count == 0 ? 'Mulai Batch' : 'Mulai Batch ($count sampel)'),
        ),
      ],
    );
  }

  // --------------------------------------------------------------- proses

  Widget _buildProgress(BuildContext context, BatchState state) {
    final total = state.files.length;
    final finishedCount = state.files.where((f) {
      if (f.status == UploadStatus.failed) return true;
      final a = state.analysisOf(f);
      return a != null && a.isFinished;
    }).length;

    final done = state.phase == BatchPhase.finished;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          state.detail?.batch.name ?? 'Batch',
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          done
              ? 'Batch selesai diproses'
              : 'Memproses $finishedCount dari $total sampel...',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: total == 0 ? null : finishedCount / total,
            minHeight: 10,
          ),
        ),
        if (done) ...[
          const SizedBox(height: 16),
          _SummaryCard(state: state),
        ],
        const SizedBox(height: 16),
        for (final f in state.files)
          _SampleTile(
            file: f,
            analysis: state.analysisOf(f),
          ),
        if (done) ...[
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => context.push('/history'),
            child: const Text('Lihat di Riwayat'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => context.read<BatchBloc>().add(const BatchReset()),
            child: const Text('Batch Baru'),
          ),
        ],
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final BatchState state;

  const _SummaryCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.detail?.summary;
    final failedUploads =
        state.files.where((f) => f.status == UploadStatus.failed).length;
    final failed = (s?.failed ?? 0) + failedUploads;

    Widget cell(String label, int value, Color color) => Expanded(
          child: Column(
            children: [
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(fontSize: 11)),
            ],
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan Lot',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final g in Grade.values)
                  cell(g.label, s?.gradeCount(g) ?? 0, gradeColor(g)),
                cell('Gagal', failed, Colors.grey),
              ],
            ),
            if (s?.avgConfidence != null) ...[
              const SizedBox(height: 12),
              Text(
                'Rata-rata keyakinan: ${s!.avgConfidence!.toStringAsFixed(1)}%',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SampleTile extends StatelessWidget {
  final BatchFile file;
  final Analysis? analysis;

  const _SampleTile({required this.file, required this.analysis});

  @override
  Widget build(BuildContext context) {
    final a = analysis;

    String label;
    Color color = Theme.of(context).colorScheme.onSurfaceVariant;
    VoidCallback? onTap;

    if (file.status == UploadStatus.failed) {
      label = 'Gagal unggah';
      color = Colors.red;
      onTap =
          () => _showError(context, file.error ?? 'Gagal mengunggah gambar.');
    } else if (file.status == UploadStatus.waiting) {
      label = 'Menunggu';
    } else if (file.status == UploadStatus.uploading) {
      label = 'Mengunggah...';
    } else if (a == null || a.status == AnalysisStatus.processing) {
      label = 'Memproses${a != null ? ' ${a.progress}%' : '...'}';
      color = AppTheme.blue;
    } else if (a.status == AnalysisStatus.done && a.grade != null) {
      final conf = a.confidence;
      label = conf == null
          ? a.grade!.label
          : '${a.grade!.label} • ${conf.toStringAsFixed(1)}%';
      color = gradeColor(a.grade!);
      onTap = () => context.push('/result', extra: a);
    } else if (a.status == AnalysisStatus.cancelled) {
      label = 'Dibatalkan';
    } else {
      label = 'Ditolak / gagal';
      color = Colors.red;
      onTap = () => _showError(
            context,
            a.errorMessage ?? 'Analisis gagal diproses.',
          );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            file.file,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            cacheWidth: 150,
            errorBuilder: (_, __, ___) => const SizedBox(
              width: 48,
              height: 48,
              child: Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
        title: Text(
          file.sampleCode,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sampel tidak dapat dianalisis'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
