import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/analysis.dart';
import '../repositories/analysis_repository.dart';

class SubmitAnalysis implements UseCase<Analysis, SubmitParams> {
  final AnalysisRepository repository;
  SubmitAnalysis(this.repository);

  @override
  Future<Either<Failure, Analysis>> call(SubmitParams p) {
    return repository.submit(
      image: p.image,
      sampleCode: p.sampleCode,
      variety: p.variety,
      batchId: p.batchId,
    );
  }
}

class SubmitParams extends Equatable {
  final File image;
  final String sampleCode;
  final String? variety;
  final String? batchId;
  const SubmitParams({required this.image, required this.sampleCode, this.variety, this.batchId});

  @override
  List<Object?> get props => [image.path, sampleCode, variety, batchId];
}
