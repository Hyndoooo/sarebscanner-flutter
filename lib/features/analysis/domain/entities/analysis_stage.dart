import 'analysis.dart';

const analysisStepCount = 6;

/// Memetakan tahap dari backend (stage/progress) ke nomor langkah di layar (0-5).
int analysisStepIndex(Analysis? analysis) {
  if (analysis == null) return 0;
  final stage = (analysis.stage ?? '').toLowerCase();
  if (stage.contains('normalisasi') || stage.contains('akuisisi')) return 0;
  if (stage.contains('warna') || stage.contains('pre-process')) return 1;
  if (stage.contains('segmentasi') || stage.contains('kontur')) return 2;
  if (stage.contains('ekstraksi')) return 3;
  if (stage.contains('seleksi') || stage.contains('pso')) return 4;
  if (stage.contains('klasifikasi') || stage.contains('knn')) return 5;
  final p = analysis.progress;
  if (p >= 90) return 5;
  if (p >= 70) return 4;
  if (p >= 50) return 3;
  if (p >= 30) return 2;
  if (p >= 10) return 1;
  return 0;
}
