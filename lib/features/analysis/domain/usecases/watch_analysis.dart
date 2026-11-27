import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/analysis.dart';
import '../repositories/analysis_repository.dart';

class WatchAnalysis implements StreamUseCase<Analysis, String> {
  final AnalysisRepository repository;
  WatchAnalysis(this.repository);

  @override
  Stream<Either<Failure, Analysis>> call(String id) => repository.watch(id);
}
