import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../network/dio_client.dart';
import '../network/network_info.dart';

// AUTH
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

// ANALYSIS
import '../../features/analysis/data/datasources/analysis_local_datasource.dart';
import '../../features/analysis/data/datasources/analysis_remote_datasource.dart';
import '../../features/analysis/data/repositories/analysis_repository_impl.dart';
import '../../features/analysis/domain/repositories/analysis_repository.dart';
import '../../features/analysis/domain/usecases/submit_analysis.dart';
import '../../features/analysis/domain/usecases/watch_analysis.dart';
import '../../features/analysis/presentation/bloc/analysis_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ==========================================
  // CORE
  // ==========================================

  if (!sl.isRegistered<FirebaseAuth>()) {
    sl.registerLazySingleton<FirebaseAuth>(
      () => FirebaseAuth.instance,
    );
  }

  if (!sl.isRegistered<Dio>()) {
    sl.registerLazySingleton<Dio>(
      () => DioClient.create(sl<FirebaseAuth>()),
    );
  }

  if (!sl.isRegistered<NetworkInfo>()) {
    sl.registerLazySingleton<NetworkInfo>(
      () => NetworkInfoImpl(),
    );
  }

  // ==========================================
  // AUTH DATA SOURCE
  // ==========================================

  if (!sl.isRegistered<AuthRemoteDataSource>()) {
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(
        auth: sl<FirebaseAuth>(),
        dio: sl<Dio>(),
      ),
    );
  }

  // ==========================================
  // AUTH REPOSITORY
  // ==========================================

  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        sl<AuthRemoteDataSource>(),
      ),
    );
  }

  // ==========================================
  // AUTH USE CASES
  // ==========================================

  if (!sl.isRegistered<GetCurrentUser>()) {
    sl.registerLazySingleton<GetCurrentUser>(
      () => GetCurrentUser(sl<AuthRepository>()),
    );
  }

  if (!sl.isRegistered<SignInWithGoogle>()) {
    sl.registerLazySingleton<SignInWithGoogle>(
      () => SignInWithGoogle(sl<AuthRepository>()),
    );
  }

  if (!sl.isRegistered<SignOut>()) {
    sl.registerLazySingleton<SignOut>(
      () => SignOut(sl<AuthRepository>()),
    );
  }

  // ==========================================
  // ANALYSIS DATA SOURCES
  // ==========================================

  if (!sl.isRegistered<AnalysisRemoteDataSource>()) {
    sl.registerLazySingleton<AnalysisRemoteDataSource>(
      () => AnalysisRemoteDataSourceImpl(sl<Dio>()),
    );
  }

  if (!sl.isRegistered<AnalysisLocalDataSource>()) {
    sl.registerLazySingleton<AnalysisLocalDataSource>(
      () => AnalysisLocalDataSourceImpl(),
    );
  }

  // ==========================================
  // ANALYSIS REPOSITORY
  // ==========================================

  if (!sl.isRegistered<AnalysisRepository>()) {
    sl.registerLazySingleton<AnalysisRepository>(
      () => AnalysisRepositoryImpl(
        remote: sl<AnalysisRemoteDataSource>(),
        local: sl<AnalysisLocalDataSource>(),
        network: sl<NetworkInfo>(),
      ),
    );
  }

  // ==========================================
  // ANALYSIS USE CASES
  // ==========================================

  if (!sl.isRegistered<SubmitAnalysis>()) {
    sl.registerLazySingleton<SubmitAnalysis>(
      () => SubmitAnalysis(sl<AnalysisRepository>()),
    );
  }

  if (!sl.isRegistered<WatchAnalysis>()) {
    sl.registerLazySingleton<WatchAnalysis>(
      () => WatchAnalysis(sl<AnalysisRepository>()),
    );
  }

  // ==========================================
  // BLOCS
  // ==========================================

  if (!sl.isRegistered<AuthBloc>()) {
    sl.registerFactory<AuthBloc>(
      () => AuthBloc(
        getCurrentUser: sl<GetCurrentUser>(),
        signInWithGoogle: sl<SignInWithGoogle>(),
        signOut: sl<SignOut>(),
      ),
    );
  }

  if (!sl.isRegistered<AnalysisBloc>()) {
    sl.registerFactory<AnalysisBloc>(
      () => AnalysisBloc(
        submitAnalysis: sl<SubmitAnalysis>(),
        watchAnalysis: sl<WatchAnalysis>(),
      ),
    );
  }
}
