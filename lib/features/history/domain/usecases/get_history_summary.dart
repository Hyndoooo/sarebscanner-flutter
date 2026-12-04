import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/history_summary.dart';
import '../repositories/history_repository.dart';

class GetHistorySummary implements UseCase<HistorySummary, NoParams> {
  final HistoryRepository repository;
  GetHistorySummary(this.repository);

  @override
  Future<Either<Failure, HistorySummary>> call(NoParams params) =>
      repository.getSummary();
}
