import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../analysis/domain/entities/analysis.dart';
import '../../domain/entities/exported_file.dart';
import '../../domain/entities/history_filter.dart';
import '../../domain/entities/history_summary.dart';
import '../../domain/repositories/history_repository.dart';
import '../datasources/history_remote_datasource.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final HistoryRemoteDataSource remote;

  HistoryRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, List<Analysis>>> getHistory(HistoryFilter filter) =>
      _guard<List<Analysis>>(() async => remote.getHistory(filter));

  @override
  Future<Either<Failure, HistorySummary>> getSummary() =>
      _guard<HistorySummary>(() async => remote.getSummary());

  @override
  Future<Either<Failure, ExportedFile>> exportMonth(
    DateTime month, {
    required bool asPdf,
  }) =>
      _guard<ExportedFile>(
        () => remote.exportMonth(month, asPdf: asPdf),
        fallback: 'Gagal membuat berkas rekap',
      );

  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function() run, {
    String fallback = 'Data riwayat tidak dapat dibaca',
  }) async {
    try {
      return Right(await run());
    } on UnauthorizedException {
      return const Left(UnauthorizedFailure());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      debugPrint('History repository export error: $e');
      return Left(ServerFailure(fallback));
    }
  }
}
