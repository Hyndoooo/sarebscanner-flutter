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

// HISTORY
import '../../features/history/data/datasources/history_remote_datasource.dart';
import '../../features/history/data/repositories/history_repository_impl.dart';
import '../../features/history/domain/repositories/history_repository.dart';
import '../../features/history/domain/usecases/export_history.dart';
import '../../features/history/domain/usecases/get_history.dart';
import '../../features/history/domain/usecases/get_history_summary.dart';
import '../../features/history/presentation/bloc/history_bloc.dart';

// BATCH
import '../../features/batch/data/datasources/batch_remote_datasource.dart';
import '../../features/batch/data/repositories/batch_repository_impl.dart';
import '../../features/batch/domain/repositories/batch_repository.dart';
import '../../features/batch/domain/usecases/create_batch.dart';
import '../../features/batch/domain/usecases/get_batch.dart';
import '../../features/batch/presentation/bloc/batch_bloc.dart';

// HOME
import '../../features/home/domain/usecases/get_recent_analyses.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // CORE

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

  // AUTH DATA SOURCE

  if (!sl.isRegistered<AuthRemoteDataSource>()) {
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(
        auth: sl<FirebaseAuth>(),
        dio: sl<Dio>(),
      ),
    );
  }

  // AUTH REPOSITORY

  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        sl<AuthRemoteDataSource>(),
      ),
    );
  }

  // AUTH USE CASES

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

  // ANALYSIS DATA SOURCES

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

  // ANALYSIS REPOSITORY

  if (!sl.isRegistered<AnalysisRepository>()) {
    sl.registerLazySingleton<AnalysisRepository>(
      () => AnalysisRepositoryImpl(
        remote: sl<AnalysisRemoteDataSource>(),
        local: sl<AnalysisLocalDataSource>(),
        network: sl<NetworkInfo>(),
      ),
    );
  }

  // ANALYSIS USE CASES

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

  // HISTORY DATA SOURCE

  if (!sl.isRegistered<HistoryRemoteDataSource>()) {
    sl.registerLazySingleton<HistoryRemoteDataSource>(
      () => HistoryRemoteDataSourceImpl(sl<Dio>()),
    );
  }

  // HISTORY REPOSITORY

  if (!sl.isRegistered<HistoryRepository>()) {
    sl.registerLazySingleton<HistoryRepository>(
      () => HistoryRepositoryImpl(
        remote: sl<HistoryRemoteDataSource>(),
      ),
    );
  }

  // HISTORY USE CASES

  if (!sl.isRegistered<GetHistory>()) {
    sl.registerLazySingleton<GetHistory>(
      () => GetHistory(sl<HistoryRepository>()),
    );
  }

  if (!sl.isRegistered<GetHistorySummary>()) {
    sl.registerLazySingleton<GetHistorySummary>(
      () => GetHistorySummary(sl<HistoryRepository>()),
    );
  }

  if (!sl.isRegistered<ExportHistory>()) {
    sl.registerLazySingleton<ExportHistory>(
      () => ExportHistory(sl<HistoryRepository>()),
    );
  }

  // BATCH

  if (!sl.isRegistered<BatchRemoteDataSource>()) {
    sl.registerLazySingleton<BatchRemoteDataSource>(
      () => BatchRemoteDataSourceImpl(sl<Dio>()),
    );
  }

  if (!sl.isRegistered<BatchRepository>()) {
    sl.registerLazySingleton<BatchRepository>(
      () => BatchRepositoryImpl(remote: sl<BatchRemoteDataSource>()),
    );
  }

  if (!sl.isRegistered<CreateBatch>()) {
    sl.registerLazySingleton<CreateBatch>(
      () => CreateBatch(sl<BatchRepository>()),
    );
  }

  if (!sl.isRegistered<GetBatch>()) {
    sl.registerLazySingleton<GetBatch>(
      () => GetBatch(sl<BatchRepository>()),
    );
  }

  // HOME

  if (!sl.isRegistered<GetRecentAnalyses>()) {
    sl.registerLazySingleton<GetRecentAnalyses>(
      () => GetRecentAnalyses(sl<HistoryRepository>()),
    );
  }

  // BLOCS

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

  if (!sl.isRegistered<HistoryBloc>()) {
    sl.registerFactory<HistoryBloc>(
      () => HistoryBloc(
        getHistory: sl<GetHistory>(),
        getHistorySummary: sl<GetHistorySummary>(),
        exportHistory: sl<ExportHistory>(),
      ),
    );
  }

  if (!sl.isRegistered<BatchBloc>()) {
    sl.registerFactory<BatchBloc>(
      () => BatchBloc(
        createBatch: sl<CreateBatch>(),
        getBatch: sl<GetBatch>(),
        submitAnalysis: sl<SubmitAnalysis>(),
      ),
    );
  }

  if (!sl.isRegistered<HomeBloc>()) {
    sl.registerFactory<HomeBloc>(
      () => HomeBloc(
        getRecentAnalyses: sl<GetRecentAnalyses>(),
      ),
    );
  }
}
