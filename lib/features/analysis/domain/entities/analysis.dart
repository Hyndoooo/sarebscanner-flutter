import 'package:equatable/equatable.dart';

enum Grade { bagus, sedang, kurangBaik }

enum AnalysisStatus { processing, done, failed, cancelled }

enum Consistency { presisiTinggi, perluTinjau }

/// Satu bukti numerik di balik sebuah penyebab (nilai sampel vs batas profil Bagus).
class CauseDetail extends Equatable {
  final String label;
  final double value;
  final double limit;
  final String direction;

  const CauseDetail({
    required this.label,
    required this.value,
    required this.limit,
    required this.direction,
  });

  @override
  List<Object?> get props => [label, value, limit, direction];
}

/// Penyebab mutu belum Bagus, dengan Certainty Factor (cf: 0..1).
class RecommendationCause extends Equatable {
  final String key;
  final String title;
  final String explanation;
  final String level;
  final double cf;
  final List<CauseDetail> details;

  const RecommendationCause({
    required this.key,
    required this.title,
    required this.explanation,
    required this.level,
    required this.cf,
    this.details = const [],
  });

  @override
  List<Object?> get props => [key, title, explanation, level, cf, details];
}

/// Hasil mesin rekomendasi (pohon aturan + Certainty Factor).
class Explanation extends Equatable {
  final String status;
  final String summary;
  final List<RecommendationCause> causes;
  final List<String> recommendations;

  const Explanation({
    required this.status,
    required this.summary,
    this.causes = const [],
    this.recommendations = const [],
  });

  bool get meetsStandard => status == 'memenuhi_standar';

  @override
  List<Object?> get props => [status, summary, causes, recommendations];
}

class Analysis extends Equatable {
  final String id;
  final String sampleCode;
  final String? variety;
  final String imageUrl;
  final AnalysisStatus status;
  final String? stage;
  final int progress;
  final Grade? grade;

  final double? wholePct;
  final double? brokenPct;
  final double? defectPct;
  final double? confidence;

  final Map<String, double> probabilities;
  final int? selectedFeatureCount;
  final String? modelVersion;
  final Map<String, dynamic> modelInfo;

  final Consistency? consistency;
  final String? narrative;
  final String? errorMessage;
  final DateTime createdAt;

  /// URL gambar dari backend: original, enhanced, segmentation, mask.
  final Map<String, String> images;
  final Explanation? explanation;

  const Analysis({
    required this.id,
    required this.sampleCode,
    this.variety,
    this.imageUrl = '',
    required this.status,
    this.stage,
    this.progress = 0,
    this.grade,
    this.wholePct,
    this.brokenPct,
    this.defectPct,
    this.confidence,
    this.probabilities = const {},
    this.selectedFeatureCount,
    this.modelVersion,
    this.modelInfo = const {},
    this.consistency,
    this.narrative,
    this.errorMessage,
    required this.createdAt,
    this.images = const {},
    this.explanation,
  });

  bool get isFinished => status != AnalysisStatus.processing;

  @override
  List<Object?> get props => [
        id,
        sampleCode,
        status,
        stage,
        progress,
        grade,
        wholePct,
        brokenPct,
        defectPct,
        confidence,
        probabilities,
        selectedFeatureCount,
        modelVersion,
        modelInfo,
        errorMessage,
        images,
        explanation,
      ];
}
