import '../../../analysis/domain/entities/analysis.dart';
import '../../domain/entities/history_summary.dart';

class HistorySummaryModel extends HistorySummary {
  const HistorySummaryModel({
    required super.total,
    required super.monthTotal,
    super.monthAvgConfidence,
    super.monthByGrade,
  });

  factory HistorySummaryModel.fromJson(Map<String, dynamic> json) {
    final byGrade = json['month_by_grade'];

    int count(String key) =>
        byGrade is Map ? (byGrade[key] as num?)?.toInt() ?? 0 : 0;

    return HistorySummaryModel(
      total: (json['total'] as num?)?.toInt() ?? 0,
      monthTotal: (json['month_total'] as num?)?.toInt() ?? 0,
      monthAvgConfidence: (json['month_avg_confidence'] as num?)?.toDouble(),
      monthByGrade: {
        Grade.bagus: count('Bagus'),
        Grade.sedang: count('Sedang'),
        Grade.kurangBaik: count('Kurang Baik'),
      },
    );
  }
}
