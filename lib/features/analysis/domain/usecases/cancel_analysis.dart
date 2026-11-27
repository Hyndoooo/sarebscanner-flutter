import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/analysis_repository.dart';

class CancelAnalysis implements UseCase<Unit, String> {
  final AnalysisRepository repository;
  CancelAnalysis(this.repository);

  @override
  Future<Either<Failure, Unit>> call(String id) => repository.cancel(id);
}
