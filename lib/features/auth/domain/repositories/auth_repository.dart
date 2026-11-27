import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AppUser>> signInWithGoogle();
  Future<Either<Failure, AppUser?>> getCurrentUser();
  Future<Either<Failure, Unit>> signOut();
}
