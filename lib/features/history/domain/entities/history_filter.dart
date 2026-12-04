import 'package:equatable/equatable.dart';

import '../../../analysis/domain/entities/analysis.dart';

/// Parameter pengambilan riwayat: pencarian, filter mutu, dan paginasi.
class HistoryFilter extends Equatable {
  static const pageSize = 20;

  final String query;
  final Grade? grade;
  final int skip;
  final int limit;

  const HistoryFilter({
    this.query = '',
    this.grade,
    this.skip = 0,
    this.limit = pageSize,
  });

  bool get isFiltering => query.trim().isNotEmpty || grade != null;

  HistoryFilter copyWith({String? query, int? skip, int? limit}) {
    return HistoryFilter(
      query: query ?? this.query,
      grade: grade,
      skip: skip ?? this.skip,
      limit: limit ?? this.limit,
    );
  }

  @override
  List<Object?> get props => [query, grade, skip, limit];
}
