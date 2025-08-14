part of 'my_post_list_bloc.dart';

sealed class MyPostListEvent extends Equatable {
  const MyPostListEvent();

  @override
  List<Object> get props => [];
}

final class MyPostListFetched extends MyPostListEvent {
  const MyPostListFetched({required this.userId});

  final String userId;

  @override
  List<Object> get props => [userId];
}

final class MyPostListNextPageFetched extends MyPostListEvent {
  const MyPostListNextPageFetched({required this.userId});

  final String userId;

  @override
  List<Object> get props => [userId];
}

final class _MyPostBusEventReceived extends MyPostListEvent {
  const _MyPostBusEventReceived({required this.event});

  final PostBusEvent event;

  @override
  List<Object> get props => [event];
}

final class _MyProfileBusEventReceived extends MyPostListEvent {
  const _MyProfileBusEventReceived({required this.profile});

  final Profile profile;

  @override
  List<Object> get props => [profile];
}
