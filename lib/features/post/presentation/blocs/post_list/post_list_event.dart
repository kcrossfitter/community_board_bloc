part of 'post_list_bloc.dart';

sealed class PostListEvent extends Equatable {
  const PostListEvent();

  @override
  List<Object> get props => [];
}

final class PostListFetched extends PostListEvent {}

final class PostListNextPageFetched extends PostListEvent {}

final class PostListRefreshed extends PostListEvent {}

final class PostLikeToggled extends PostListEvent {
  const PostLikeToggled({required this.post});

  final PostDisplay post;

  @override
  List<Object> get props => [post];
}

/// PostListNewPostPrepended, PostListScrollToTopRequested,
/// PostListScrollEventConsumed is related to Realtime feature
final class PostListNewPostPrepended extends PostListEvent {
  const PostListNewPostPrepended({required this.post});

  final PostDisplay post;

  @override
  List<Object> get props => [post];
}

final class PostListScrollToTopRequested extends PostListEvent {}

final class PostListScrollEventConsumed extends PostListEvent {}

final class _PostBusEventReceived extends PostListEvent {
  const _PostBusEventReceived({required this.event});

  final PostBusEvent event;

  @override
  List<Object> get props => [event];
}

final class _ProfileBusEventReceived extends PostListEvent {
  const _ProfileBusEventReceived({required this.profile});

  final Profile profile;

  @override
  List<Object> get props => [profile];
}
