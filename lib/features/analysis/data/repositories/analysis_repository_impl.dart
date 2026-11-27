import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/analysis.dart';
import '../../domain/repositories/analysis_repository.dart';
import '../datasources/analysis_local_datasource.dart';
import '../datasources/analysis_remote_datasource.dart';

class AnalysisRepositoryImpl implements AnalysisRepository {
  final AnalysisRemoteDataSource remote;
  final AnalysisLocalDataSource local;
  final NetworkInfo network;

  AnalysisRepositoryImpl({required this.remote, required this.local, required this.network});

  @override
  Future<Either<Failure, Analysis>> submit({
    required File image,
    required String sampleCode,
    String? variety,
    String? batchId,
  }) =>
      _guard(() => remote.submit(image, sampleCode, variety, batchId));

  @override
  Future<Either<Failure, Analysis>> get(String id) => _guard(() => remote.get(id));

  @override
  Future<Either<Failure, Unit>> cancel(String id) => _guard(() async {
        await remote.cancel(id);
        return unit;
      });

  @override
  Stream<Either<Failure, Analysis>> watch(String id) async* {
    while (true) {
      final res = await _guard(() => remote.get(id));
      yield res;
      final stop = res.fold((_) => true, (a) => a.isFinished);
      if (stop) break;
      await Future.delayed(ApiConstants.pollInterval);
    }
  }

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
