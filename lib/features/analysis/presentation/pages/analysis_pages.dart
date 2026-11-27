import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/usecases/submit_analysis.dart';
import '../bloc/analysis_bloc.dart';
import '../../domain/entities/analysis.dart';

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

class _AnalysisProgressViewState extends State<_AnalysisProgressView> {
  final TextEditingController _sampleCodeController = TextEditingController();

  bool _submitted = false;

  @override
  void dispose() {
    _sampleCodeController.dispose();
    super.dispose();
  }

  void _startAnalysis() {
    if (widget.image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gambar sampel tidak ditemukan'),
        ),
      );
      return;
    }

    final sampleCode = _sampleCodeController.text.trim();

    if (sampleCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan kode sampel terlebih dahulu'),
        ),
      );
      return;
    }

    setState(() {
      _submitted = true;
    });

    context.read<AnalysisBloc>().add(
          AnalysisSubmitted(
            SubmitParams(
              image: widget.image!,
              sampleCode: sampleCode,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pemeriksaan'),
      ),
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

          if (state is AnalysisCancelledState) {
            context.go('/home');
          }
        },
        builder: (context, state) {
          final Analysis? analysis =
              state is AnalysisInProgress ? state.analysis : null;

          final progress = analysis?.progress ?? 0;
          final stage = analysis?.stage ?? 'Menunggu proses analisis';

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
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),

              // Pratinjau gambar sampel
              Container(
                height: 210,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EAF0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: widget.image == null
                    ? const Icon(
                        Icons.grain,
                        size: 80,
                        color: Colors.brown,
                      )
                    : Image.file(
                        widget.image!,
                        fit: BoxFit.cover,
                      ),
              ),

              const SizedBox(height: 20),

              // Input kode sampel
              TextField(
                controller: _sampleCodeController,
                enabled: !_submitted,
                decoration: const InputDecoration(
                  labelText: 'Kode Sampel',
                  hintText: 'Contoh: BR-001',
                  prefixIcon: Icon(Icons.qr_code),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 18),

              if (!_submitted)
                ElevatedButton(
                  onPressed: _startAnalysis,
                  child: const Text('Mulai Analisis'),
                ),

              // Informasi progres
              if (_submitted) ...[
                Row(
                  children: [
                    const Text(
                      'Progres Komputasi',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$progress%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                LinearProgressIndicator(
                  value: (progress / 100).clamp(0.0, 1.0),
                  minHeight: 9,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 10),
                Text(
                  stage,
                  style: const TextStyle(
                    color: Colors.black54,
                  ),
                ),
              ],

              const SizedBox(height: 24),

              const _Step(
                title: 'Akuisisi & Normalisasi Citra',
                subtitle: 'Persiapan dan normalisasi gambar sampel.',
              ),
              const _Step(
                title: 'Pre-processing Warna',
                subtitle: 'Penyesuaian warna dan peningkatan kualitas citra.',
              ),
              const _Step(
                title: 'Segmentasi Kontur Tiap Bulir',
                subtitle: 'Deteksi area dan bentuk bulir beras.',
              ),
              const _Step(
                title: 'Ekstraksi Fitur Citra',
                subtitle: 'Menghitung fitur tekstur dan geometri bulir beras.',
              ),
              const _Step(
                title: 'Seleksi Fitur PSO',
                subtitle:
                    'Memilih fitur terbaik menggunakan Particle Swarm Optimization.',
              ),
              const _Step(
                title: 'Klasifikasi KNN',
                subtitle:
                    'Menentukan kategori mutu menggunakan K-Nearest Neighbors.',
              ),

              // Pesan kesalahan
              if (state is AnalysisError) ...[
                const SizedBox(height: 12),
                Text(
                  state.message,
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _submitted = false;
                    });
                  },
                  child: const Text('Coba Lagi'),
                ),
              ],

              // Tombol pembatalan hanya saat proses berlangsung
              if (state is AnalysisInProgress && analysis != null) ...[
                const SizedBox(height: 18),
                OutlinedButton(
                  onPressed: () {
                    context.read<AnalysisBloc>().add(
                          AnalysisCancelled(analysis.id),
                        );
                  },
                  child: const Text('Batalkan Analisis'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String title;
  final String subtitle;

  const _Step({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(
        Icons.radio_button_unchecked,
        color: Colors.grey,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11),
      ),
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
                Icons.check_circle,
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
            analysis.narrative ??
                'Klasifikasi mutu sampel berdasarkan model KNN-PSO.',
            style: const TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 18),

          // Identitas sampel
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFECE7D9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.grain,
                  size: 65,
                  color: Colors.brown,
                ),
                const SizedBox(height: 8),
                Text(
                  'Kode Sampel: ${analysis.sampleCode}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Confidence
          const Text(
            'TINGKAT KEYAKINAN MODEL',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            _percentage(analysis.confidence),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.blue,
            ),
          ),

          const SizedBox(height: 20),

          // Probabilitas setiap kelas
          const Text(
            'PROBABILITAS KLASIFIKASI',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 12),

          if (analysis.probabilities.isEmpty)
            const Text(
              'Data probabilitas tidak tersedia.',
              style: TextStyle(
                color: Colors.black54,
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

          const SizedBox(height: 12),

          // Parameter model
          const Text(
            'PARAMETER MODEL',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),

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
// KOMPONEN PARAMETER HASIL
// ======================================================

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
              style: const TextStyle(
                color: Colors.black54,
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
