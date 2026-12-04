import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../analysis/domain/entities/analysis.dart';
import '../../../analysis/domain/usecases/submit_analysis.dart';
import '../../domain/entities/batch.dart';
import '../../domain/usecases/create_batch.dart';
import '../../domain/usecases/get_batch.dart';

const int kMaxBatchFiles = 20;

// ---------------------------------------------------------------- events

abstract class BatchEvent extends Equatable {
  const BatchEvent();

  @override
  List<Object?> get props => [];
}

class BatchFilesAdded extends BatchEvent {
  final List<File> files;
  const BatchFilesAdded(this.files);

  @override
  List<Object?> get props => [files.map((f) => f.path).toList()];
}

class BatchFileRemoved extends BatchEvent {
  final int index;
  const BatchFileRemoved(this.index);

  @override
  List<Object?> get props => [index];
}

class BatchStarted extends BatchEvent {
  final String name;
  const BatchStarted(this.name);

  @override
  List<Object?> get props => [name];
}

class BatchReset extends BatchEvent {
  const BatchReset();
}

// ----------------------------------------------------------------- state

enum BatchPhase { idle, running, finished }

enum UploadStatus { waiting, uploading, uploaded, failed }

class BatchFile extends Equatable {
  final File file;
  final String sampleCode;
  final UploadStatus status;
  final String? analysisId;
  final String? error;

  const BatchFile({
    required this.file,
    required this.sampleCode,
    this.status = UploadStatus.waiting,
    this.analysisId,
    this.error,
  });

  BatchFile copyWith({
    UploadStatus? status,
    String? analysisId,
    String? error,
  }) =>
      BatchFile(
        file: file,
        sampleCode: sampleCode,
        status: status ?? this.status,
        analysisId: analysisId ?? this.analysisId,
        error: error ?? this.error,
      );

  @override
  List<Object?> get props => [file.path, sampleCode, status, analysisId, error];
}

class BatchState extends Equatable {
  final BatchPhase phase;
  final List<BatchFile> files;
  final BatchDetail? detail;

  /// Pesan singkat untuk snackbar (galat / peringatan).
  final String? message;

  const BatchState({
    this.phase = BatchPhase.idle,
    this.files = const [],
    this.detail,
    this.message,
  });

  BatchState copyWith({
    BatchPhase? phase,
    List<BatchFile>? files,
    BatchDetail? detail,
    String? message,
    bool clearMessage = false,
  }) =>
      BatchState(
        phase: phase ?? this.phase,
        files: files ?? this.files,
        detail: detail ?? this.detail,
        message: clearMessage ? null : (message ?? this.message),
      );

  /// Analisis di server untuk satu berkas (null bila belum ada / belum terkirim).
  Analysis? analysisOf(BatchFile f) {
    final id = f.analysisId;
    if (id == null) return null;

    for (final a in detail?.items ?? const <Analysis>[]) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  List<Object?> get props => [phase, files, detail, message];
}

// ------------------------------------------------------------------ bloc

class BatchBloc extends Bloc<BatchEvent, BatchState> {
  final CreateBatch createBatch;
  final GetBatch getBatch;
  final SubmitAnalysis submitAnalysis;

  /// Jumlah unggahan yang berjalan bersamaan. Dibatasi agar server
  /// tidak memproses terlalu banyak citra sekaligus.
  static const _uploadWorkers = 2;
  static const _pollInterval = Duration(milliseconds: 1500);
  static const _maxPollFailures = 5;

  BatchBloc({
    required this.createBatch,
    required this.getBatch,
    required this.submitAnalysis,
  }) : super(const BatchState()) {
    on<BatchFilesAdded>(_onFilesAdded);
    on<BatchFileRemoved>(_onFileRemoved);
    on<BatchStarted>(_onStarted);
    on<BatchReset>((_, emit) => emit(const BatchState()));
  }

  String _prefix() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'SRB-${n.year}${two(n.month)}${two(n.day)}-'
        '${two(n.hour)}${two(n.minute)}${two(n.second)}';
  }

  void _onFilesAdded(BatchFilesAdded event, Emitter<BatchState> emit) {
    if (state.phase != BatchPhase.idle) return;

    final existing = state.files.map((f) => f.file.path).toSet();
    final added = event.files.where((f) => !existing.contains(f.path)).toList();

    final room = kMaxBatchFiles - state.files.length;
    final accepted = added.take(room < 0 ? 0 : room).toList();

    emit(state.copyWith(
      files: [
        ...state.files,
        for (final f in accepted) BatchFile(file: f, sampleCode: ''),
      ],
      message: added.length > accepted.length
          ? 'Maksimal $kMaxBatchFiles gambar per batch.'
          : null,
      clearMessage: added.length <= accepted.length,
    ));
  }

  void _onFileRemoved(BatchFileRemoved event, Emitter<BatchState> emit) {
    if (state.phase != BatchPhase.idle) return;
    if (event.index < 0 || event.index >= state.files.length) return;

    final files = [...state.files]..removeAt(event.index);
    emit(state.copyWith(files: files, clearMessage: true));
  }

  Future<void> _onStarted(BatchStarted event, Emitter<BatchState> emit) async {
    if (state.phase != BatchPhase.idle || state.files.isEmpty) return;

    // Kode sampel unik per gambar: SRB-tanggal-jam-nomor.
    final prefix = _prefix();
    final files = <BatchFile>[
      for (var i = 0; i < state.files.length; i++)
        BatchFile(
          file: state.files[i].file,
          sampleCode: '$prefix-${(i + 1).toString().padLeft(2, '0')}',
        ),
    ];

    emit(BatchState(phase: BatchPhase.running, files: files));

    // 1. Buat batch.
    final created = await createBatch(event.name);
    final batch = created.fold<Batch?>((_) => null, (b) => b);

    if (batch == null) {
      emit(BatchState(
        files: state.files,
        message: created.fold((f) => f.message, (_) => null),
      ));
      return;
    }

    // 2. Unggah (beberapa pekerja) sambil memantau status batch.
    var uploading = true;
    final upload = _uploadAll(batch.id, emit).whenComplete(() {
      uploading = false;
    });

    var failures = 0;
    BatchDetail? detail;
    String? message;

    while (true) {
      await Future.delayed(_pollInterval);
      if (emit.isDone || isClosed) return;

      final result = await getBatch(batch.id);

      final stop = result.fold<bool>(
        (failure) {
          failures++;
          if (failures >= _maxPollFailures) {
            message = failure.message;
            return true;
          }
          return false;
        },
        (d) {
          failures = 0;
          detail = d;
          return false;
        },
      );

      if (emit.isDone || isClosed) return;
      emit(state.copyWith(detail: detail));

      if (stop) break;

      final sent =
          state.files.where((f) => f.status == UploadStatus.uploaded).length;

      if (!uploading &&
          detail != null &&
          detail!.summary.processing == 0 &&
          detail!.summary.total >= sent) {
        break;
      }
    }

    await upload;
    if (emit.isDone || isClosed) return;

    emit(state.copyWith(
      phase: BatchPhase.finished,
      detail: detail,
      message: message,
    ));
  }

  Future<void> _uploadAll(String batchId, Emitter<BatchState> emit) async {
    var next = 0;

    Future<void> worker() async {
      while (!isClosed && !emit.isDone) {
        if (next >= state.files.length) return;
        final index = next++;

        _update(index, emit, (f) => f.copyWith(status: UploadStatus.uploading));

        final file = state.files[index];

        final result = await submitAnalysis(SubmitParams(
          image: file.file,
          sampleCode: file.sampleCode,
          batchId: batchId,
        ));

        if (isClosed || emit.isDone) return;

        result.fold(
          (failure) => _update(
            index,
            emit,
            (f) => f.copyWith(
              status: UploadStatus.failed,
              error: failure.message,
            ),
          ),
          (analysis) => _update(
            index,
            emit,
            (f) => f.copyWith(
              status: UploadStatus.uploaded,
              analysisId: analysis.id,
            ),
          ),
        );
      }
    }

    await Future.wait([for (var i = 0; i < _uploadWorkers; i++) worker()]);
  }

  void _update(
    int index,
    Emitter<BatchState> emit,
    BatchFile Function(BatchFile) change,
  ) {
    if (isClosed || emit.isDone) return;

    final files = [...state.files];
    files[index] = change(files[index]);
    emit(state.copyWith(files: files));
  }
}
