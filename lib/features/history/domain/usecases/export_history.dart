import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/exported_file.dart';
import '../repositories/history_repository.dart';

class ExportHistoryParams extends Equatable {
  final DateTime month;
  final bool asPdf;

  const ExportHistoryParams({required this.month, required this.asPdf});

  @override
  List<Object?> get props => [month, asPdf];
}

class ExportHistory implements UseCase<ExportedFile, ExportHistoryParams> {
  final HistoryRepository repository;
  ExportHistory(this.repository);

  @override
  Future<Either<Failure, ExportedFile>> call(ExportHistoryParams params) =>
      repository.exportMonth(params.month, asPdf: params.asPdf);
}
