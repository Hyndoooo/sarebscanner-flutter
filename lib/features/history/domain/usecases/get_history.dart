import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../analysis/domain/entities/analysis.dart';
import '../entities/history_filter.dart';
import '../repositories/history_repository.dart';

class GetHistory implements UseCase<List<Analysis>, HistoryFilter> {
  final HistoryRepository repository;
  GetHistory(this.repository);

  @override
  Future<Either<Failure, List<Analysis>>> call(HistoryFilter filter) =>
      repository.getHistory(filter);
}
