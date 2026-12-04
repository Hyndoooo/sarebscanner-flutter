part of 'home_bloc.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<Analysis> recent;
  final String? message;

  const HomeState({
    this.status = HomeStatus.initial,
    this.recent = const [],
    this.message,
  });

  HomeState copyWith({
    HomeStatus? status,
    List<Analysis>? recent,
    String? message,
    bool clearMessage = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      recent: recent ?? this.recent,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [status, recent, message];
}
