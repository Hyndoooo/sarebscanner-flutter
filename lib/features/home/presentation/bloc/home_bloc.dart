import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../analysis/domain/entities/analysis.dart';
import '../../domain/usecases/get_recent_analyses.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetRecentAnalyses getRecentAnalyses;

  HomeBloc({required this.getRecentAnalyses}) : super(const HomeState()) {
    on<HomeEvent>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(HomeEvent event, Emitter<HomeState> emit) async {
    // Saat dimuat ulang, daftar lama tetap tampil sampai data baru datang.
    emit(state.copyWith(status: HomeStatus.loading, clearMessage: true));

    final result = await getRecentAnalyses(const NoParams());

    if (emit.isDone) return;

    result.fold(
      (failure) => emit(state.copyWith(
        status: HomeStatus.failure,
        message: failure.message,
      )),
      (items) => emit(state.copyWith(
        status: HomeStatus.success,
        recent: items,
        clearMessage: true,
      )),
    );
  }
}
