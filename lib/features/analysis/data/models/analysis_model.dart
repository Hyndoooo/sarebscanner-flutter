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
    super.modelInfo,
    super.consistency,
    super.narrative,
    super.errorMessage,
    required super.createdAt,
    super.images,
    super.explanation,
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
      modelInfo: _map(json['model_info']),
      consistency: _consistency(json['consistency']?.toString()),
      narrative: json['narrative']?.toString(),
      errorMessage: json['error_message']?.toString(),
      createdAt: DateTime.tryParse(
            json['created_at']?.toString() ?? '',
          ) ??
          DateTime.now(),
      images: _images(json['images']),
      explanation: _explanation(json['explanation']),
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

  static Map<String, dynamic> _map(dynamic value) {
    if (value is! Map) return {};
    return Map<String, dynamic>.from(value);
  }

  static Map<String, String> _images(dynamic value) {
    if (value is! Map) return {};
    return value.map(
      (key, item) => MapEntry(key.toString(), item.toString()),
    );
  }

  static Explanation? _explanation(dynamic value) {
    if (value is! Map) return null;

    final causes = (value['causes'] as List? ?? [])
        .whereType<Map>()
        .map(
          (c) => RecommendationCause(
            key: c['key']?.toString() ?? '',
            title: c['title']?.toString() ?? '',
            explanation: c['explanation']?.toString() ?? '',
            level: c['level']?.toString() ?? '',
            cf: (c['cf'] as num?)?.toDouble() ?? 0,
            details: (c['details'] as List? ?? [])
                .whereType<Map>()
                .map(
                  (d) => CauseDetail(
                    label: d['label']?.toString() ?? '',
                    value: (d['value'] as num?)?.toDouble() ?? 0,
                    limit: (d['limit'] as num?)?.toDouble() ?? 0,
                    direction: d['direction']?.toString() ?? '',
                  ),
                )
                .toList(),
          ),
        )
        .toList();

    final recommendations = (value['recommendations'] as List? ?? [])
        .map((e) => e.toString())
        .toList();

    return Explanation(
      status: value['status']?.toString() ?? '',
      summary: value['summary']?.toString() ?? '',
      causes: causes,
      recommendations: recommendations,
    );
  }
}
