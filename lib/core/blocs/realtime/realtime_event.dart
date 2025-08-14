part of 'realtime_bloc.dart';

sealed class RealtimeEvent extends Equatable {
  const RealtimeEvent();

  @override
  List<Object> get props => [];
}

final class RealtimeConnectionRequested extends RealtimeEvent {}

final class RealtimeDisconnectionRequested extends RealtimeEvent {}

final class _RealtimePostReceived extends RealtimeEvent {
  const _RealtimePostReceived({required this.post});

  final PostDisplay post;

  @override
  List<Object> get props => [post];
}

// ✨ 1. 연결 실패를 위한 새로운 내부 이벤트 추가
final class _RealtimeConnectionFailed extends RealtimeEvent {
  const _RealtimeConnectionFailed(this.error);
  final Object error;
  @override
  List<Object> get props => [error];
}
