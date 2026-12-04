import '../../../analysis/data/models/analysis_model.dart';
import '../../domain/entities/batch.dart';

DateTime _date(dynamic value) =>
    DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();

class BatchModel extends Batch {
  const BatchModel({
    required super.id,
    required super.name,
    required super.createdAt,
  });

  factory BatchModel.fromJson(Map<String, dynamic> json) => BatchModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Batch',
        createdAt: _date(json['created_at']),
      );
}

class BatchSummaryModel extends BatchSummary {
  const BatchSummaryModel({
    super.total,
    super.processing,
    super.done,
    super.failed,
    super.cancelled,
    super.byGrade,
    super.avgConfidence,
    super.finished,
  });

  factory BatchSummaryModel.fromJson(Map<String, dynamic> json) {
    final grades = <String, int>{};
    final raw = json['by_grade'];

    if (raw is Map) {
      raw.forEach((k, v) => grades[k.toString()] = (v as num?)?.toInt() ?? 0);
    }

    return BatchSummaryModel(
      total: (json['total'] as num?)?.toInt() ?? 0,
      processing: (json['processing'] as num?)?.toInt() ?? 0,
      done: (json['done'] as num?)?.toInt() ?? 0,
      failed: (json['failed'] as num?)?.toInt() ?? 0,
      cancelled: (json['cancelled'] as num?)?.toInt() ?? 0,
      byGrade: grades,
      avgConfidence: (json['avg_confidence'] as num?)?.toDouble(),
      finished: json['finished'] == true,
    );
  }
}

class BatchDetailModel extends BatchDetail {
  const BatchDetailModel({
    required super.batch,
    required super.summary,
    required super.items,
  });

  factory BatchDetailModel.fromJson(Map<String, dynamic> json) {
    final items = json['items'];

    return BatchDetailModel(
      batch: BatchModel.fromJson(json),
      summary: BatchSummaryModel.fromJson(
        Map<String, dynamic>.from(json['summary'] as Map? ?? const {}),
      ),
      items: items is List
          ? items
              .whereType<Map>()
              .map((e) => AnalysisModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }
}
