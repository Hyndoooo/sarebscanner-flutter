part of 'analysis_bloc.dart';

sealed class AnalysisState extends Equatable {
  const AnalysisState();

  @override
  List<Object?> get props => [];
}

class AnalysisIdle extends AnalysisState {
  const AnalysisIdle();
}

class AnalysisUploading extends AnalysisState {
  const AnalysisUploading();
}

class AnalysisInProgress extends AnalysisState {
  final Analysis analysis;
  final int displayStep;

  const AnalysisInProgress(this.analysis, {this.displayStep = 0});

  @override
  List<Object?> get props => [analysis, displayStep];
}

class AnalysisSuccess extends AnalysisState {
  final Analysis analysis;

  const AnalysisSuccess(this.analysis);

  @override
  List<Object?> get props => [analysis];
}

class AnalysisError extends AnalysisState {
  final String message;

  const AnalysisError(this.message);

  @override
  List<Object?> get props => [message];
}

class AnalysisCancelledState extends AnalysisState {
  const AnalysisCancelledState();
}
