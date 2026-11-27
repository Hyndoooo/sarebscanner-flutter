import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/analysis.dart';
import '../repositories/analysis_repository.dart';

class GetAnalysis implements UseCase<Analysis, String> {
  final AnalysisRepository repository;
  GetAnalysis(this.repository);

  @override
  Future<Either<Failure, Analysis>> call(String id) => repository.get(id);
}
