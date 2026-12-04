import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../analysis/domain/entities/analysis.dart';
import '../../../history/domain/entities/history_filter.dart';
import '../../../history/domain/repositories/history_repository.dart';

/// Mengambil analisis selesai terbaru lewat HistoryRepository.
class GetRecentAnalyses implements UseCase<List<Analysis>, NoParams> {
  static const count = 2;

  final HistoryRepository repository;
  GetRecentAnalyses(this.repository);

  @override
  Future<Either<Failure, List<Analysis>>> call(NoParams params) =>
      repository.getHistory(const HistoryFilter(limit: count));
}
