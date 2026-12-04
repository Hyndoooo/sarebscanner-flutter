import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/batch.dart';

abstract class BatchRepository {
  Future<Either<Failure, Batch>> createBatch(String? name);
  Future<Either<Failure, BatchDetail>> getBatch(String id);
}
