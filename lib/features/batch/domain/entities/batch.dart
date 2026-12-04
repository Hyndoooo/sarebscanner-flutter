import 'package:equatable/equatable.dart';

import '../../../analysis/domain/entities/analysis.dart';

class Batch extends Equatable {
  final String id;
  final String name;
  final DateTime createdAt;

  const Batch({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, name, createdAt];
}

/// Ringkasan satu lot, dihitung oleh backend.
class BatchSummary extends Equatable {
  final int total;
  final int processing;
  final int done;
  final int failed;
  final int cancelled;

  /// Jumlah per mutu: 'Bagus', 'Sedang', 'Kurang Baik'.
  final Map<String, int> byGrade;

  /// Rata-rata keyakinan (persen) dari sampel yang selesai.
  final double? avgConfidence;
  final bool finished;

  const BatchSummary({
    this.total = 0,
    this.processing = 0,
    this.done = 0,
    this.failed = 0,
    this.cancelled = 0,
    this.byGrade = const {},
    this.avgConfidence,
    this.finished = false,
  });

  int gradeCount(Grade grade) =>
      byGrade[switch (grade) {
        Grade.bagus => 'Bagus',
        Grade.sedang => 'Sedang',
        Grade.kurangBaik => 'Kurang Baik',
      }] ??
      0;

  @override
  List<Object?> get props => [
        total,
        processing,
        done,
        failed,
        cancelled,
        byGrade,
        avgConfidence,
        finished,
      ];
}

class BatchDetail extends Equatable {
  final Batch batch;
  final BatchSummary summary;
  final List<Analysis> items;

  const BatchDetail({
    required this.batch,
    required this.summary,
    required this.items,
  });

  @override
  List<Object?> get props => [batch, summary, items];
}
