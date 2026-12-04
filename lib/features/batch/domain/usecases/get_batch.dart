import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/batch.dart';
import '../repositories/batch_repository.dart';

/// GET /batches/{id}. Parameter: id batch.
class GetBatch implements UseCase<BatchDetail, String> {
  final BatchRepository repository;

  GetBatch(this.repository);

  @override
  Future<Either<Failure, BatchDetail>> call(String id) =>
      repository.getBatch(id);
}
