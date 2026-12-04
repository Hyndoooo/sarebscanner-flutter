import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../analysis/domain/entities/analysis.dart';
import '../../domain/entities/exported_file.dart';
import '../../domain/entities/history_filter.dart';
import '../../domain/entities/history_summary.dart';
import '../../domain/usecases/export_history.dart';
import '../../domain/usecases/get_history.dart';
import '../../domain/usecases/get_history_summary.dart';

part 'history_event.dart';
part 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final GetHistory getHistory;
  final GetHistorySummary getHistorySummary;
  final ExportHistory exportHistory;

  static const _searchDebounce = Duration(milliseconds: 400);

  // Nilai terbaru dari kolom pencarian dan chip. Disimpan di sini (bukan di
  // state) supaya ketikan yang masih menunggu debounce tidak hilang ketika
  // pengguna keburu mengganti chip.
  String _query = '';
  Grade? _grade;

  // Naik setiap ada muat ulang; hasil permintaan lama dibuang.
  int _generation = 0;

  HistoryBloc({
    required this.getHistory,
    required this.getHistorySummary,
    required this.exportHistory,
  }) : super(const HistoryState()) {
    on<HistoryReloadEvent>(_onReload, transformer: restartable());
    on<HistoryLoadMore>(_onLoadMore, transformer: droppable());
    on<HistoryExportRequested>(_onExportRequested, transformer: droppable());
  }

  Future<void> _onReload(
    HistoryReloadEvent event,
    Emitter<HistoryState> emit,
  ) async {
    var debounce = false;
    var refresh = false;
    var reloadSummary = false;

    switch (event) {
      case HistoryStarted():
        reloadSummary = true;
      case HistoryRefreshed():
        refresh = true;
        reloadSummary = true;
      case HistoryQueryChanged(:final query):
        _query = query;
        debounce = true;
      case HistoryGradeChanged(:final grade):
        _grade = grade;
    }

    final generation = ++_generation;

    if (debounce) {
      await Future<void>.delayed(_searchDebounce);
      if (emit.isDone || generation != _generation) return;
    }

    final filter = HistoryFilter(query: _query.trim(), grade: _grade);

    // Ketikan yang hasilnya sama dengan pencarian sebelumnya tidak perlu
    // memanggil server lagi (misalnya hanya menambah spasi).
    if (debounce &&
        state.status == HistoryStatus.success &&
        filter.query == state.filter.query &&
        filter.grade == state.filter.grade) {
      return;
    }

    emit(state.copyWith(
      status: HistoryStatus.loading,
      filter: filter,
      // Saat tarik-untuk-segarkan daftar lama tetap tampil; saat filter
      // berubah daftar dikosongkan agar tidak terlihat seperti hasil filter.
      items: refresh ? state.items : const [],
      loadingMore: false,
      clearMessage: true,
    ));

    final historyFuture = getHistory(filter);
    final summaryFuture =
        reloadSummary ? getHistorySummary(const NoParams()) : null;

    final result = await historyFuture;
    final summaryResult = summaryFuture == null ? null : await summaryFuture;

    if (emit.isDone || generation != _generation) return;

    // Ringkasan yang gagal dimuat tidak menggagalkan daftar.
    final summary = summaryResult == null
        ? state.summary
        : summaryResult.fold((_) => state.summary, (s) => s);

    result.fold(
      (failure) => emit(state.copyWith(
        status: HistoryStatus.failure,
        summary: summary,
        message: failure.message,
      )),
      (items) => emit(state.copyWith(
        status: HistoryStatus.success,
        items: items,
        summary: summary,
        hasMore: items.length >= filter.limit,
        loadingMore: false,
        clearMessage: true,
      )),
    );
  }

  Future<void> _onLoadMore(
    HistoryLoadMore event,
    Emitter<HistoryState> emit,
  ) async {
    if (state.status != HistoryStatus.success ||
        !state.hasMore ||
        state.loadingMore) {
      return;
    }

    final generation = _generation;
    final next = state.filter.copyWith(skip: state.items.length);

    emit(state.copyWith(loadingMore: true, clearMessage: true));

    final result = await getHistory(next);

    if (emit.isDone || generation != _generation) return;

    result.fold(
      (failure) => emit(state.copyWith(
        loadingMore: false,
        message: failure.message,
      )),
      (more) {
        // Analisis baru bisa menggeser offset; buang duplikat berdasarkan id.
        final known = state.items.map((e) => e.id).toSet();

        emit(state.copyWith(
          items: [
            ...state.items,
            ...more.where((e) => !known.contains(e.id)),
          ],
          hasMore: more.length >= next.limit,
          loadingMore: false,
        ));
      },
    );
  }

  Future<void> _onExportRequested(
    HistoryExportRequested event,
    Emitter<HistoryState> emit,
  ) async {
    emit(state.copyWith(
      exporting: true,
      clearMessage: true,
      clearExportedFile: true,
    ));

    final result = await exportHistory(ExportHistoryParams(
      month: event.month,
      asPdf: event.asPdf,
    ));

    result.fold(
      (failure) => emit(state.copyWith(
        exporting: false,
        message: failure.message,
      )),
      (file) => emit(state.copyWith(
        exporting: false,
        exportedFile: file,
        clearMessage: true,
      )),
    );
  }
}
