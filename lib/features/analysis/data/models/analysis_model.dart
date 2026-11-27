import '../../domain/entities/analysis.dart';

class AnalysisModel extends Analysis {
  const AnalysisModel({
    required super.id,
    required super.sampleCode,
    super.variety,
    super.imageUrl,
    required super.status,
    super.stage,
    super.progress,
    super.grade,
    super.wholePct,
    super.brokenPct,
    super.defectPct,
    super.confidence,
    super.probabilities,
    super.selectedFeatureCount,
    super.modelVersion,
    super.consistency,
    super.narrative,
    super.errorMessage,
    required super.createdAt,
  });

  factory AnalysisModel.fromJson(Map<String, dynamic> json) {
    return AnalysisModel(
      id: json['id']?.toString() ?? '',
      sampleCode: json['sample_code']?.toString() ?? '-',
      variety: json['variety']?.toString(),
      imageUrl: json['image_url']?.toString() ?? '',
      status: _status(json['status']?.toString()),
      stage: json['stage']?.toString(),
      progress: (json['progress'] as num?)?.toInt() ?? 100,
      grade: _grade(json['grade']?.toString()),
      wholePct: (json['whole_pct'] as num?)?.toDouble(),
      brokenPct: (json['broken_pct'] as num?)?.toDouble(),
      defectPct: (json['defect_pct'] as num?)?.toDouble(),
      confidence: (json['confidence'] as num?)?.toDouble(),
      probabilities: _probabilities(json['probabilities']),
      selectedFeatureCount: (json['selected_feature_count'] as num?)?.toInt(),
      modelVersion: json['model_version']?.toString(),
      consistency: _consistency(json['consistency']?.toString()),
      narrative: json['narrative']?.toString(),
      errorMessage: json['error_message']?.toString(),
      createdAt: DateTime.tryParse(
            json['created_at']?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }

  static AnalysisStatus _status(String? value) {
    switch (value?.toLowerCase()) {
      case 'done':
        return AnalysisStatus.done;
      case 'failed':
        return AnalysisStatus.failed;
      case 'cancelled':
        return AnalysisStatus.cancelled;
      default:
        return AnalysisStatus.processing;
    }
  }

  static Grade? _grade(String? value) {
    final normalized = value?.toLowerCase().replaceAll('_', ' ').trim();

    switch (normalized) {
      case 'bagus':
        return Grade.bagus;
      case 'sedang':
        return Grade.sedang;
      case 'kurang baik':
        return Grade.kurangBaik;
      default:
        return null;
    }
  }

  static Consistency? _consistency(String? value) {
    switch (value?.toLowerCase()) {
      case 'presisi_tinggi':
        return Consistency.presisiTinggi;
      case 'perlu_tinjau':
        return Consistency.perluTinjau;
      default:
        return null;
    }
  }

  static Map<String, double> _probabilities(dynamic value) {
    if (value is! Map) return {};

    return value.map(
      (key, item) => MapEntry(
        key.toString(),
        item is num ? item.toDouble() : 0.0,
      ),
    );
  }
}
