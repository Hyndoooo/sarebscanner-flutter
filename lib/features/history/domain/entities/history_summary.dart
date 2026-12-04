import 'package:equatable/equatable.dart';

import '../../../analysis/domain/entities/analysis.dart';

/// Ringkasan riwayat: total keseluruhan dan statistik bulan berjalan.
class HistorySummary extends Equatable {
  final int total;
  final int monthTotal;

  /// Rata-rata keyakinan model bulan ini, dalam persen (0..100).
  final double? monthAvgConfidence;
  final Map<Grade, int> monthByGrade;

  const HistorySummary({
    required this.total,
    required this.monthTotal,
    this.monthAvgConfidence,
    this.monthByGrade = const {},
  });

  int countOf(Grade grade) => monthByGrade[grade] ?? 0;

  @override
  List<Object?> get props =>
      [total, monthTotal, monthAvgConfidence, monthByGrade];
}
