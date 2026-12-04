import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/analysis.dart';
import '../../domain/entities/analysis_stage.dart';
import '../../domain/usecases/submit_analysis.dart';
import '../../domain/usecases/watch_analysis.dart';

part 'analysis_event.dart';
part 'analysis_state.dart';

class AnalysisBloc extends Bloc<AnalysisEvent, AnalysisState> {
  final SubmitAnalysis submitAnalysis;
  final WatchAnalysis watchAnalysis;

  StreamSubscription? _analysisSubscription;
  int _shownStep = -1;
  bool _stopped = false;
  static const _stepDelay = Duration(milliseconds: 450);

  AnalysisBloc({
    required this.submitAnalysis,
    required this.watchAnalysis,
  }) : super(const AnalysisIdle()) {
    on<AnalysisSubmitted>(_onAnalysisSubmitted);
    on<AnalysisWatchRequested>(_onAnalysisWatchRequested);
    on<AnalysisCancelled>(_onAnalysisCancelled);
    on<_AnalysisUpdated>(_onAnalysisUpdated, transformer: sequential());
    on<_AnalysisFailed>(_onAnalysisFailed);
  }

  Future<void> _onAnalysisSubmitted(
    AnalysisSubmitted event,
    Emitter<AnalysisState> emit,
  ) async {
    _shownStep = -1;
    _stopped = false;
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

  /// Menampilkan tiap tahap minimal sebentar agar tidak terlewat
  /// ketika backend menyelesaikan beberapa tahap dalam satu polling.
  Future<void> _advanceTo(
    int target,
    Analysis analysis,
    Emitter<AnalysisState> emit,
  ) async {
    while (_shownStep < target && !_stopped && !emit.isDone) {
      _shownStep++;
      emit(AnalysisInProgress(analysis, displayStep: _shownStep));
      await Future.delayed(_stepDelay);
    }
  }

  Future<void> _onAnalysisUpdated(
    _AnalysisUpdated event,
    Emitter<AnalysisState> emit,
  ) async {
    if (_stopped) return;

    final analysis = event.analysis;

    switch (analysis.status) {
      case AnalysisStatus.processing:
        await _advanceTo(analysisStepIndex(analysis), analysis, emit);
        if (!_stopped && !emit.isDone) {
          emit(AnalysisInProgress(
            analysis,
            displayStep: _shownStep < 0 ? 0 : _shownStep,
          ));
        }
        break;
      case AnalysisStatus.done:
        await _analysisSubscription?.cancel();
        await _advanceTo(analysisStepCount - 1, analysis, emit);
        if (!_stopped && !emit.isDone) emit(AnalysisSuccess(analysis));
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
    _stopped = true;
    await _analysisSubscription?.cancel();
    emit(const AnalysisCancelledState());
  }

  @override
  Future<void> close() async {
    _stopped = true;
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
