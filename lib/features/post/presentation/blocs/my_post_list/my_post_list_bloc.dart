import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/sealed_class_state.dart';
import '../../../../profile/domain/entities/profile.dart';
import '../../../../../core/domain/bus/profile_event_bus.dart';
import '../../../domain/usecases/get_my_posts_usecase.dart';
import '../../../../../core/domain/bus/post_event_bus.dart';
import '../post_list/post_list_bloc.dart';

part 'my_post_list_event.dart';
part 'my_post_list_state.dart';

const _pageSize = 3;

@injectable
class MyPostListBloc extends Bloc<MyPostListEvent, MyPostListState> {
  MyPostListBloc({
    required GetMyPostsUseCase getMyPostsUseCase,
    required PostEventBus postEventBus,
    required ProfileEventBus profileEventBus,
  }) : _getMyPostsUseCase = getMyPostsUseCase,
       _postEventBus = postEventBus,
       _profileEventBus = profileEventBus,
       super(const MyPostListInitial()) {
    on<MyPostListFetched>(_onMyPostListFetched);
    on<MyPostListNextPageFetched>(_onMyPostListNextPageFetched);
    on<_MyPostBusEventReceived>(_onMyPostBusEventReceived);
    on<_MyProfileBusEventReceived>(_onMyProfileBusEventReceived);

    _postEventBusSubscription = _postEventBus.stream.listen((event) {
      add(_MyPostBusEventReceived(event: event));
    });

    _profileEventBusSubscription = _profileEventBus.stream.listen((event) {
      if (event is ProfileUpdatedDispatched) {
        add(_MyProfileBusEventReceived(profile: event.profile));
      }
    });
  }

  final GetMyPostsUseCase _getMyPostsUseCase;
  final PostEventBus _postEventBus;
  final ProfileEventBus _profileEventBus;
  StreamSubscription<PostBusEvent>? _postEventBusSubscription;
  StreamSubscription<ProfileBusEvent>? _profileEventBusSubscription;

  // Bloc이 담당하는 사용자의 ID를 저장할 변수
  String? _userId;

  Future<void> _onMyPostListFetched(
    MyPostListFetched event,
    Emitter<MyPostListState> emit,
  ) async {
    // BLoC이 어떤 사용자의 목록을 담당하는지 ID를 저장
    _userId = event.userId;
    emit(const MyPostListLoadInProgress());

    final result = await _getMyPostsUseCase(
      GetMyPostsParams(userId: event.userId, offset: 0, limit: _pageSize),
    );

    result.fold(
      (failure) {
        emit(MyPostListLoadFailure(failure: failure));
      },
      (posts) {
        emit(
          MyPostListLoadSuccess(
            data: PostListStateModel(
              posts: posts,
              hasReachedMax: posts.length < _pageSize,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onMyPostListNextPageFetched(
    MyPostListNextPageFetched event,
    Emitter<PostListState> emit,
  ) async {
    _userId = event.userId;

    if (state is MyPostListLoadInProgress) return;
    final currentModel = state.currentOrPreviousData;
    if (currentModel == null || currentModel.hasReachedMax) return;

    emit(MyPostListLoadInProgress(prevData: currentModel));

    await Future.delayed(const Duration(seconds: 1));

    final result = await _getMyPostsUseCase(
      GetMyPostsParams(
        userId: event.userId,
        offset: currentModel.posts.length,
        limit: _pageSize,
      ),
    );

    result.fold(
      (failure) {
        emit(MyPostListLoadFailure(failure: failure, prevData: currentModel));
      },
      (newPosts) {
        emit(
          MyPostListLoadSuccess(
            data: currentModel.copyWith(
              posts: currentModel.posts + newPosts,
              hasReachedMax: newPosts.length < _pageSize,
            ),
          ),
        );
      },
    );
  }

  void _onMyPostBusEventReceived(
    _MyPostBusEventReceived event,
    Emitter<PostListState> emit,
  ) {
    final currentModel = state.currentOrPreviousData;
    if (currentModel == null) return;

    switch (event.event) {
      case PostCreatedDispatched(post: final newPost):
        if (newPost.authorId == _userId) {
          final newList = [newPost, ...currentModel.posts];
          emit(
            MyPostListLoadSuccess(data: currentModel.copyWith(posts: newList)),
          );
        }
      case PostUpdatedDispatched(post: final updatedPost):
        final newList = currentModel.posts.map((p) {
          return p.postId == updatedPost.postId ? updatedPost : p;
        }).toList();
        emit(
          MyPostListLoadSuccess(data: currentModel.copyWith(posts: newList)),
        );

      case PostDeletedDispatched(postId: final deletedPostId):
        final newList = currentModel.posts
            .where((p) => p.postId != deletedPostId)
            .toList();
        emit(
          MyPostListLoadSuccess(data: currentModel.copyWith(posts: newList)),
        );
    }
  }

  void _onMyProfileBusEventReceived(
    _MyProfileBusEventReceived event,
    Emitter<PostListState> emit,
  ) {
    final currentModel = state.currentOrPreviousData;
    if (currentModel == null) return;

    final updatedProfile = event.profile;
    final newPosts = currentModel.posts.map((post) {
      if (post.authorId == updatedProfile.id) {
        return post.copyWith(
          authorUsername: updatedProfile.username,
          authorAvatarUrl: () => updatedProfile.avatarUrl,
        );
      }
      return post;
    }).toList();

    emit(MyPostListLoadSuccess(data: currentModel.copyWith(posts: newPosts)));
  }

  @override
  Future<void> close() {
    _postEventBusSubscription?.cancel();
    _profileEventBusSubscription?.cancel();
    return super.close();
  }
}
