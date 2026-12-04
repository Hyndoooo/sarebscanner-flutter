import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/batch.dart';
import '../../domain/repositories/batch_repository.dart';
import '../datasources/batch_remote_datasource.dart';

class BatchRepositoryImpl implements BatchRepository {
  final BatchRemoteDataSource remote;

  BatchRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, Batch>> createBatch(String? name) =>
      _guard<Batch>(() => remote.createBatch(name));

  @override
  Future<Either<Failure, BatchDetail>> getBatch(String id) =>
      _guard<BatchDetail>(() => remote.getBatch(id));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on UnauthorizedException {
      return const Left(UnauthorizedFailure());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
