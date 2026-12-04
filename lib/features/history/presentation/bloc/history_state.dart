part of 'history_bloc.dart';

enum HistoryStatus { initial, loading, success, failure }

class HistoryState extends Equatable {
  final HistoryStatus status;
  final List<Analysis> items;
  final HistorySummary? summary;
  final HistoryFilter filter;
  final bool hasMore;
  final bool loadingMore;
  final String? message;
  final bool exporting;
  final ExportedFile? exportedFile;

  const HistoryState({
    this.status = HistoryStatus.initial,
    this.items = const [],
    this.summary,
    this.filter = const HistoryFilter(),
    this.hasMore = false,
    this.loadingMore = false,
    this.message,
    this.exporting = false,
    this.exportedFile,
  });

  HistoryState copyWith({
    HistoryStatus? status,
    List<Analysis>? items,
    HistorySummary? summary,
    HistoryFilter? filter,
    bool? hasMore,
    bool? loadingMore,
    String? message,
    bool clearMessage = false,
    bool? exporting,
    ExportedFile? exportedFile,
    bool clearExportedFile = false,
  }) {
    return HistoryState(
      status: status ?? this.status,
      items: items ?? this.items,
      summary: summary ?? this.summary,
      filter: filter ?? this.filter,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      message: clearMessage ? null : (message ?? this.message),
      exporting: exporting ?? this.exporting,
      exportedFile:
          clearExportedFile ? null : (exportedFile ?? this.exportedFile),
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        summary,
        filter,
        hasMore,
        loadingMore,
        message,
        exporting,
        exportedFile,
      ];
}
