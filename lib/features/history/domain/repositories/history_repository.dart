import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../analysis/domain/entities/analysis.dart';
import '../entities/exported_file.dart';
import '../entities/history_filter.dart';
import '../entities/history_summary.dart';

abstract class HistoryRepository {
  Future<Either<Failure, List<Analysis>>> getHistory(HistoryFilter filter);
  Future<Either<Failure, HistorySummary>> getSummary();
  Future<Either<Failure, ExportedFile>> exportMonth(
    DateTime month, {
    required bool asPdf,
  });
}
