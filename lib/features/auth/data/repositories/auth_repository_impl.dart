import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  AuthRepositoryImpl(this.remote);

  @override
  Future<Either<Failure, AppUser>> signInWithGoogle() =>
      _guard(() => remote.signInWithGoogle());

  @override
  Future<Either<Failure, AppUser?>> getCurrentUser() =>
      _guard(() => remote.currentUser());

  @override
  Future<Either<Failure, Unit>> signOut() => _guard(() async {
        await remote.signOut();
        return unit;
      });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on UnauthorizedException {
      return const Left(AuthFailure('Login dibatalkan atau tidak valid'));
    } on NetworkException {
      return const Left(NetworkFailure());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(AuthFailure());
    }
  }
}
