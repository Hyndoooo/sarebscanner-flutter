import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/batch.dart';
import '../repositories/batch_repository.dart';

/// POST /batches. Parameter: nama batch (boleh null).
class CreateBatch implements UseCase<Batch, String?> {
  final BatchRepository repository;

  CreateBatch(this.repository);

  @override
  Future<Either<Failure, Batch>> call(String? name) =>
      repository.createBatch(name);
}
