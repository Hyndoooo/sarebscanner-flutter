import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/usecases/submit_analysis.dart';
import '../bloc/analysis_bloc.dart';
import '../../domain/entities/analysis.dart';
import '../../domain/entities/analysis_stage.dart';
import '../widgets/auth_network_image.dart';

class AnalysisProgressPage extends StatelessWidget {
  const AnalysisProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final image = GoRouterState.of(context).extra as File?;

    return BlocProvider(
      create: (_) => sl<AnalysisBloc>(),
      child: _AnalysisProgressView(image: image),
    );
  }
}

class _AnalysisProgressView extends StatefulWidget {
  final File? image;

  const _AnalysisProgressView({required this.image});

  @override
  State<_AnalysisProgressView> createState() => _AnalysisProgressViewState();
}

class _AnalysisProgressViewState extends State<_AnalysisProgressView>
    with SingleTickerProviderStateMixin {
  late final String _sampleCode;
  late final AnimationController _glowController;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _sampleCode = _generateSampleCode();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  String _generateSampleCode() {
    final now = DateTime.now();
    final date = '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
    final time = '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    final unique = (now.microsecond % 10000).toString().padLeft(4, '0');
    return 'SRB-$date-$time-$unique';
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  void _startAnalysis() {
    if (widget.image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gambar sampel tidak ditemukan')),
      );
      return;
    }

    setState(() => _submitted = true);
    context.read<AnalysisBloc>().add(
          AnalysisSubmitted(
            SubmitParams(image: widget.image!, sampleCode: _sampleCode),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pemeriksaan')),
      body: BlocConsumer<AnalysisBloc, AnalysisState>(
        listener: (context, state) {
          if (state is AnalysisSuccess) {
            context.go('/result', extra: state.analysis);
          }
          if (state is AnalysisError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
          if (state is AnalysisCancelledState) context.go('/home');
        },
        builder: (context, state) {
          final Analysis? analysis =
              state is AnalysisInProgress ? state.analysis : null;
          const stepTitles = [
            'Akuisisi & Normalisasi Citra',
            'Pre-processing Warna',
            'Segmentasi Kontur Tiap Bulir',
            'Ekstraksi Fitur Citra',
            'Penerapan Fitur Terpilih (PSO)',
            'Klasifikasi KNN',
          ];
          final int currentStep =
              state is AnalysisInProgress ? state.displayStep : 0;
          final int progress = state is AnalysisInProgress
              ? (currentStep + 1) * 100 ~/ analysisStepCount
              : 0;
          final String stage = state is AnalysisInProgress
              ? stepTitles[currentStep]
              : (state is AnalysisUploading
                  ? 'Mengunggah gambar sampel...'
                  : 'Menunggu proses analisis');
          final isWorking = _submitted &&
              (state is AnalysisUploading || state is AnalysisInProgress);

          return ListView(
            padding: const EdgeInsets.all(22),
            children: [
              const Text(
                'ANALISIS MUTU BERAS',
                style: TextStyle(
                  color: AppTheme.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Menganalisis Sampel Beras',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              Container(
                height: 210,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EAF0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: widget.image == null
                    ? const Icon(Icons.grain, size: 80, color: Colors.brown)
                    : Image.file(widget.image!, fit: BoxFit.cover),
              ),
              const SizedBox(height: 20),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Kode Sampel (dibuat otomatis)',
                  prefixIcon: Icon(Icons.qr_code),
                  border: OutlineInputBorder(),
                ),
                child: SelectableText(
                  _sampleCode,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 18),
              if (!_submitted)
                ElevatedButton.icon(
                  onPressed: _startAnalysis,
                  icon: const Icon(Icons.analytics_outlined),
                  label: const Text('Mulai Analisis'),
                ),
              if (_submitted) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Text('Progres Komputasi',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text(
                      state is AnalysisUploading ? 'Mengunggah' : '$progress%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, child) {
                    final pulse = 0.35 + (_glowController.value * 0.65);
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isWorking
                            ? [
                                BoxShadow(
                                  color:
                                      AppTheme.blue.withValues(
                                        alpha: 0.35 * pulse,
                                      ),
                                  blurRadius: 7 + (10 * pulse),
                                  spreadRadius: 1 + pulse,
                                ),
                              ]
                            : null,
                      ),
                      child: child,
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: state is AnalysisUploading ||
                              (isWorking && progress == 0)
                          ? null
                          : progress / 100,
                      minHeight: 11,
                      backgroundColor:
                          Colors.blue.withValues(alpha: 0.12),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppTheme.blue),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  stage,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              _Step(
                title: 'Akuisisi & Normalisasi Citra',
                subtitle: 'Persiapan dan normalisasi gambar sampel.',
                status: _stepStatus(0, currentStep, isWorking),
              ),
              _Step(
                title: 'Pre-processing Warna',
                subtitle: 'Penyesuaian warna dan peningkatan kualitas citra.',
                status: _stepStatus(1, currentStep, isWorking),
              ),
              _Step(
                title: 'Segmentasi Kontur Tiap Bulir',
                subtitle: 'Deteksi area dan bentuk bulir beras.',
                status: _stepStatus(2, currentStep, isWorking),
              ),
              _Step(
                title: 'Ekstraksi Fitur Citra',
                subtitle: 'Menghitung fitur tekstur dan geometri bulir beras.',
                status: _stepStatus(3, currentStep, isWorking),
              ),
              _Step(
                title: 'Penerapan Fitur Terpilih (PSO)',
                subtitle:
                    'Menerapkan fitur terbaik hasil optimasi PSO saat pelatihan.',
                status: _stepStatus(4, currentStep, isWorking),
              ),
              _Step(
                title: 'Klasifikasi KNN',
                subtitle:
                    'Menentukan kategori mutu menggunakan K-Nearest Neighbors.',
                status: _stepStatus(5, currentStep, isWorking),
              ),
              if (state is AnalysisError) ...[
                const SizedBox(height: 12),
                Text(state.message, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => setState(() => _submitted = false),
                  child: const Text('Coba Lagi'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => context.go('/scan'),
                  child: const Text('Ambil Foto Lain'),
                ),
              ],
              if (state is AnalysisInProgress && analysis != null) ...[
                const SizedBox(height: 18),
                OutlinedButton(
                  onPressed: () => context
                      .read<AnalysisBloc>()
                      .add(AnalysisCancelled(analysis.id)),
                  child: const Text('Batalkan Analisis'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  _StepStatus _stepStatus(int index, int current, bool working) {
    if (!_submitted) return _StepStatus.upcoming;
    if (index < current) return _StepStatus.completed;
    if (index == current && working) return _StepStatus.active;
    return _StepStatus.upcoming;
  }
}

enum _StepStatus { completed, active, upcoming }

class _Step extends StatelessWidget {
  final String title;
  final String subtitle;
  final _StepStatus status;

  const _Step({
    required this.title,
    required this.subtitle,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    switch (status) {
      case _StepStatus.completed:
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case _StepStatus.active:
        color = AppTheme.blue;
        icon = Icons.autorenew;
        break;
      case _StepStatus.upcoming:
        color = Colors.grey;
        icon = Icons.radio_button_unchecked;
        break;
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: status == _StepStatus.active ? AppTheme.blue : null,
        ),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
    );
  }
}

// ======================================================
// HALAMAN HASIL ANALISIS
// ======================================================

class AnalysisResultPage extends StatelessWidget {
  const AnalysisResultPage({super.key});

  String _gradeText(Grade? grade) {
    switch (grade) {
      case Grade.bagus:
        return 'BAGUS';
      case Grade.sedang:
        return 'SEDANG';
      case Grade.kurangBaik:
        return 'KURANG BAIK';
      default:
        return 'BELUM DIKETAHUI';
    }
  }

  Color _gradeColor(Grade? grade) {
    switch (grade) {
      case Grade.bagus:
        return AppTheme.green;
      case Grade.sedang:
        return Colors.orange;
      case Grade.kurangBaik:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _gradeIcon(Grade? grade) {
    switch (grade) {
      case Grade.bagus:
        return Icons.check_circle;
      case Grade.sedang:
        return Icons.warning_amber_rounded;
      case Grade.kurangBaik:
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  String _percentage(double? value) {
    if (value == null) return '-';

    return '${value.toStringAsFixed(2)}%';
  }

  String _probabilityName(String value) {
    switch (value.toLowerCase().replaceAll('_', ' ').trim()) {
      case 'bagus':
        return 'Bagus';
      case 'sedang':
        return 'Sedang';
      case 'kurang baik':
        return 'Kurang Baik';
      default:
        return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;

    if (extra is! Analysis) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Hasil Analisis'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 55,
                  color: Colors.orange,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Data hasil analisis tidak ditemukan.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.go('/scan'),
                  child: const Text('Kembali ke Scan'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final analysis = extra;
    final color = _gradeColor(analysis.grade);
    final explanation = analysis.explanation;
    final originalUrl = analysis.images['original'];

    final dynamic kValue = analysis.modelInfo['k'];
    final dynamic accuracyValue = analysis.modelInfo['accuracy'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Analisis'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Hasil klasifikasi
          Row(
            children: [
              Icon(
                _gradeIcon(analysis.grade),
                color: color,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'MUTU: ${_gradeText(analysis.grade)}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            explanation?.summary.isNotEmpty == true
                ? explanation!.summary
                : (analysis.narrative ??
                    'Klasifikasi mutu sampel berdasarkan model KNN-PSO.'),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 18),

          // Foto sampel
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                if (originalUrl != null)
                  AuthNetworkImage(
                    url: originalUrl,
                    height: 220,
                    width: double.infinity,
                  )
                else
                  const Padding(
                    padding: EdgeInsets.only(top: 18),
                    child: Icon(
                      Icons.grain,
                      size: 65,
                      color: Colors.brown,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Kode Sampel: ${analysis.sampleCode}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Hasil pengolahan citra
          if (analysis.images.containsKey('enhanced') ||
              analysis.images.containsKey('segmentation')) ...[
            const SizedBox(height: 22),
            const _SectionTitle('HASIL PENGOLAHAN CITRA'),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (analysis.images['enhanced'] != null)
                  Expanded(
                    child: _ProcessedTile(
                      url: analysis.images['enhanced']!,
                      caption: 'Normalisasi (CLAHE)',
                    ),
                  ),
                if (analysis.images['segmentation'] != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ProcessedTile(
                      url: analysis.images['segmentation']!,
                      caption: 'Segmentasi kontur',
                    ),
                  ),
                ],
                if (analysis.images['mask'] != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ProcessedTile(
                      url: analysis.images['mask']!,
                      caption: 'Mask biner',
                    ),
                  ),
                ],
              ],
            ),
          ],

          const SizedBox(height: 22),

          // Confidence
          const _SectionTitle('TINGKAT KEYAKINAN MODEL'),

          const SizedBox(height: 12),

          Text(
            _percentage(analysis.confidence),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.blue,
            ),
          ),

          if (kValue != null) ...[
            const SizedBox(height: 4),
            Text(
              'Dihitung dari suara $kValue tetangga terdekat pada model KNN.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Probabilitas setiap kelas
          const _SectionTitle('PROBABILITAS KLASIFIKASI'),

          const SizedBox(height: 12),

          if (analysis.probabilities.isEmpty)
            Text(
              'Data probabilitas tidak tersedia.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            ...analysis.probabilities.entries.map((entry) {
              final probability = entry.value;

              final normalized =
                  probability > 1 ? probability / 100 : probability;

              final safeValue = normalized.clamp(0.0, 1.0).toDouble();

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _probabilityName(entry.key),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${(safeValue * 100).toStringAsFixed(2)}%',
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: safeValue,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
              );
            }),

          // Mengapa mutu ini & rekomendasi
          if (explanation != null) ...[
            const SizedBox(height: 14),
            _SectionTitle(
              explanation.meetsStandard
                  ? 'EVALUASI MUTU'
                  : 'MENGAPA MUTU BELUM BAGUS',
            ),
            const SizedBox(height: 10),
            if (explanation.meetsStandard)
              _InfoCard(
                color: AppTheme.green,
                icon: Icons.verified_outlined,
                text: explanation.summary,
              )
            else if (explanation.causes.isEmpty)
              _InfoCard(
                color: Colors.blueGrey,
                icon: Icons.info_outline,
                text: explanation.summary,
              )
            else
              ...explanation.causes.map((c) => _CauseCard(cause: c)),
            if (explanation.recommendations.isNotEmpty) ...[
              const SizedBox(height: 14),
              const _SectionTitle('REKOMENDASI'),
              const SizedBox(height: 10),
              ...explanation.recommendations.map(
                (text) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.lightbulb_outline,
                          size: 18,
                          color: Colors.amber,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          text,
                          style: const TextStyle(height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Rekomendasi bersifat umum dan berasal dari analisis fitur citra; '
                'sesuaikan dengan standar mutu beras yang berlaku.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ],

          const SizedBox(height: 20),

          // Parameter model
          const _SectionTitle('PARAMETER MODEL'),

          const SizedBox(height: 8),

          _ResultParameter(
            label: 'Algoritma',
            value: 'K-Nearest Neighbors',
          ),

          _ResultParameter(
            label: 'Optimasi',
            value: 'Particle Swarm Optimization',
          ),

          _ResultParameter(
            label: 'Fitur Terpilih',
            value: analysis.selectedFeatureCount?.toString() ?? '-',
          ),

          if (kValue != null)
            _ResultParameter(
              label: 'Jumlah Tetangga (k)',
              value: kValue.toString(),
            ),

          if (accuracyValue is num)
            _ResultParameter(
              label: 'Akurasi Uji Model',
              value: '${(accuracyValue * 100).toStringAsFixed(2)}%',
            ),

          _ResultParameter(
            label: 'Versi Model',
            value: analysis.modelVersion ?? '-',
          ),

          _ResultParameter(
            label: 'Kode Sampel',
            value: analysis.sampleCode,
          ),

          _ResultParameter(
            label: 'Tanggal Analisis',
            value: analysis.createdAt.toLocal().toString().substring(0, 16),
          ),

          const SizedBox(height: 22),

          ElevatedButton(
            onPressed: () => context.go('/scan'),
            child: const Text('Periksa Sampel Lain'),
          ),

          const SizedBox(height: 9),

          OutlinedButton(
            onPressed: () => context.go('/history'),
            child: const Text('Lihat Riwayat Analisis'),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// KOMPONEN HASIL
// ======================================================

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 11,
      ),
    );
  }
}

class _ProcessedTile extends StatelessWidget {
  final String url;
  final String caption;

  const _ProcessedTile({required this.url, required this.caption});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: AspectRatio(
            aspectRatio: 1,
            child: AuthNetworkImage(url: url),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          caption,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String text;

  const _InfoCard({
    required this.color,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
        ],
      ),
    );
  }
}

class _CauseCard extends StatelessWidget {
  final RecommendationCause cause;

  const _CauseCard({required this.cause});

  Color get _levelColor {
    switch (cause.level) {
      case 'Tinggi':
        return Colors.red;
      case 'Sedang':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final levelColor = _levelColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  cause.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: levelColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(cause.cf * 100).round()}% · ${cause.level}',
                  style: TextStyle(
                    color: levelColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            cause.explanation,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          if (cause.details.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...cause.details.map(
              (d) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• '),
                    Expanded(
                      child: Text(
                        '${d.label}: ${d.value.toStringAsFixed(2)} '
                        '(${d.direction}, batas Bagus ${d.limit.toStringAsFixed(2)})',
                        style: const TextStyle(fontSize: 12, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultParameter extends StatelessWidget {
  final String label;
  final String value;

  const _ResultParameter({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
