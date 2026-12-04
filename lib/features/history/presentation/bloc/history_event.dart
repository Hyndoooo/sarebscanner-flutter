part of 'history_bloc.dart';

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

/// Event yang memuat ulang daftar dari halaman pertama.
/// Semuanya ditangani satu handler `restartable` agar tidak saling balapan.
sealed class HistoryReloadEvent extends HistoryEvent {
  const HistoryReloadEvent();
}

class HistoryStarted extends HistoryReloadEvent {
  const HistoryStarted();
}

class HistoryRefreshed extends HistoryReloadEvent {
  const HistoryRefreshed();
}

class HistoryQueryChanged extends HistoryReloadEvent {
  final String query;

  const HistoryQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class HistoryGradeChanged extends HistoryReloadEvent {
  /// null = semua mutu.
  final Grade? grade;

  const HistoryGradeChanged(this.grade);

  @override
  List<Object?> get props => [grade];
}

class HistoryLoadMore extends HistoryEvent {
  const HistoryLoadMore();
}

class HistoryExportRequested extends HistoryEvent {
  final DateTime month;
  final bool asPdf;

  const HistoryExportRequested({
    required this.month,
    required this.asPdf,
  });

  @override
  List<Object?> get props => [month, asPdf];
}
