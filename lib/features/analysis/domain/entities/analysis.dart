import 'package:equatable/equatable.dart';

enum Grade { bagus, sedang, kurangBaik }

enum AnalysisStatus { processing, done, failed, cancelled }

enum Consistency { presisiTinggi, perluTinjau }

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

  final Consistency? consistency;
  final String? narrative;
  final String? errorMessage;
  final DateTime createdAt;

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
    this.consistency,
    this.narrative,
    this.errorMessage,
    required this.createdAt,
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
        errorMessage,
      ];
}
