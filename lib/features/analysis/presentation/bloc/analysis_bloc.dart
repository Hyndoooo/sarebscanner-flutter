import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/analysis.dart';
import '../../domain/usecases/submit_analysis.dart';
import '../../domain/usecases/watch_analysis.dart';

part 'analysis_event.dart';
part 'analysis_state.dart';

class AnalysisBloc extends Bloc<AnalysisEvent, AnalysisState> {
  final SubmitAnalysis submitAnalysis;
  final WatchAnalysis watchAnalysis;

  StreamSubscription? _analysisSubscription;

  AnalysisBloc({
    required this.submitAnalysis,
    required this.watchAnalysis,
  }) : super(const AnalysisIdle()) {
    on<AnalysisSubmitted>(_onAnalysisSubmitted);
    on<AnalysisWatchRequested>(_onAnalysisWatchRequested);
    on<AnalysisCancelled>(_onAnalysisCancelled);
    on<_AnalysisUpdated>(_onAnalysisUpdated);
    on<_AnalysisFailed>(_onAnalysisFailed);
  }

  Future<void> _onAnalysisSubmitted(
    AnalysisSubmitted event,
    Emitter<AnalysisState> emit,
  ) async {
    emit(const AnalysisUploading());

    final result = await submitAnalysis(event.params);

    result.fold(
      (failure) {
        emit(AnalysisError(failure.message));
      },
      (analysis) {
        add(_AnalysisUpdated(analysis));

        if (analysis.status == AnalysisStatus.processing) {
          add(AnalysisWatchRequested(analysis.id));
        }
      },
    );
  }

  Future<void> _onAnalysisWatchRequested(
    AnalysisWatchRequested event,
    Emitter<AnalysisState> emit,
  ) async {
    await _analysisSubscription?.cancel();

    _analysisSubscription = watchAnalysis(event.id).listen(
      (result) {
        result.fold(
          (failure) => add(_AnalysisFailed(failure.message)),
          (analysis) => add(_AnalysisUpdated(analysis)),
        );
      },
      onError: (error) {
        add(_AnalysisFailed(error.toString()));
      },
    );
  }

  Future<void> _onAnalysisUpdated(
    _AnalysisUpdated event,
    Emitter<AnalysisState> emit,
  ) async {
    final analysis = event.analysis;

    switch (analysis.status) {
      case AnalysisStatus.processing:
        emit(AnalysisInProgress(analysis));
        break;
      case AnalysisStatus.done:
        await _analysisSubscription?.cancel();
        emit(AnalysisSuccess(analysis));
        break;
      case AnalysisStatus.failed:
        await _analysisSubscription?.cancel();
        emit(AnalysisError(
          analysis.errorMessage ?? 'Analisis gagal diproses',
        ));
        break;
      case AnalysisStatus.cancelled:
        await _analysisSubscription?.cancel();
        emit(const AnalysisCancelledState());
        break;
    }
  }

  Future<void> _onAnalysisFailed(
    _AnalysisFailed event,
    Emitter<AnalysisState> emit,
  ) async {
    await _analysisSubscription?.cancel();
    emit(AnalysisError(event.message));
  }

  Future<void> _onAnalysisCancelled(
    AnalysisCancelled event,
    Emitter<AnalysisState> emit,
  ) async {
    await _analysisSubscription?.cancel();
    emit(const AnalysisCancelledState());
  }

  @override
  Future<void> close() async {
    await _analysisSubscription?.cancel();
    return super.close();
  }
}

class _AnalysisUpdated extends AnalysisEvent {
  final Analysis analysis;

  const _AnalysisUpdated(this.analysis);

  @override
  List<Object?> get props => [analysis];
}

class _AnalysisFailed extends AnalysisEvent {
  final String message;

  const _AnalysisFailed(this.message);

  @override
  List<Object?> get props => [message];
}
