import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/analysis.dart';

abstract class AnalysisRepository {
  Future<Either<Failure, Analysis>> submit({
    required File image,
    required String sampleCode,
    String? variety,
    String? batchId,
  });
  Stream<Either<Failure, Analysis>> watch(String id);
  Future<Either<Failure, Analysis>> get(String id);
  Future<Either<Failure, Unit>> cancel(String id);
}
