part of 'analysis_bloc.dart';

sealed class AnalysisEvent extends Equatable {
  const AnalysisEvent();

  @override
  List<Object?> get props => [];
}

class AnalysisSubmitted extends AnalysisEvent {
  final SubmitParams params;

  const AnalysisSubmitted(this.params);

  @override
  List<Object?> get props => [params];
}

class AnalysisWatchRequested extends AnalysisEvent {
  final String id;

  const AnalysisWatchRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class AnalysisCancelled extends AnalysisEvent {
  final String id;

  const AnalysisCancelled(this.id);

  @override
  List<Object?> get props => [id];
}
