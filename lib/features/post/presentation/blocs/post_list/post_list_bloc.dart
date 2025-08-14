import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/sealed_class_state.dart';
import '../../../../profile/domain/entities/profile.dart';
import '../../../../../core/domain/bus/profile_event_bus.dart';
import '../../../domain/entities/post_display.dart';
import '../../../domain/usecases/get_posts_usecase.dart';
import '../../../domain/usecases/toggle_like_usecase.dart';
import '../../../../../core/domain/bus/post_event_bus.dart';

part 'post_list_event.dart';
part 'post_list_state.dart';

const _pageSize = 4;

@injectable
class PostListBloc extends Bloc<PostListEvent, PostListState> {
  PostListBloc({
    required GetPostsUseCase getPostsUseCase,
    required ToggleLikeUseCase toggleLikeUseCase,
    required PostEventBus postEventBus,
    required ProfileEventBus profileEventBus,
  }) : _getPostsUseCase = getPostsUseCase,
       _toggleLikeUseCase = toggleLikeUseCase,
       _postEventBus = postEventBus,
       _profileEventBus = profileEventBus,
       super(const PostListInitial()) {
    on<PostListFetched>(_onPostListFetched);
    on<PostListNextPageFetched>(_onPostListNextPageFetched);
    on<PostListRefreshed>(_onPostListRefreshed);
    on<PostLikeToggled>(_onPostLikeToggled);
    on<PostListNewPostPrepended>(_onPostListNewPostPrepended);
    on<PostListScrollToTopRequested>(_onPostListScrollToTopRequested);
    on<PostListScrollEventConsumed>(_onPostListScrollEventConsumed);
    on<_PostBusEventReceived>(_onPostBusEventReceived);
    on<_ProfileBusEventReceived>(_onProfileBusEventReceived);

    _postEventBusSubscription = _postEventBus.stream.listen((event) {
      // PostUpdatedDispatched, PostCreatedDispatched, PostDeletedDispatched가
      // 발생하면 _PostBusEventReceived event를 dispatch 함
      add(_PostBusEventReceived(event: event));
    });

    _profileEventBusSubscription = _profileEventBus.stream.listen((event) {
      if (event is ProfileUpdatedDispatched) {
        add(_ProfileBusEventReceived(profile: event.profile));
      }
    });
  }

  final GetPostsUseCase _getPostsUseCase;
  final ToggleLikeUseCase _toggleLikeUseCase;
  final PostEventBus _postEventBus;
  final ProfileEventBus _profileEventBus;
  StreamSubscription<PostBusEvent>? _postEventBusSubscription;
  StreamSubscription<ProfileBusEvent>? _profileEventBusSubscription;

  Future<void> _onPostListFetched(
    PostListFetched event,
    Emitter<PostListState> emit,
  ) async {
    emit(const PostListLoadInProgress());

    final result = await _getPostsUseCase(
      const GetPostsParams(offset: 0, limit: _pageSize),
    );

    result.fold(
      (failure) => emit(PostListLoadFailure(failure: failure)),
      (posts) => emit(
        PostListLoadSuccess(
          data: PostListStateModel(
            posts: posts,
            hasReachedMax: posts.length < _pageSize,
          ),
        ),
      ),
    );
  }

  Future<void> _onPostListNextPageFetched(
    PostListNextPageFetched event,
    Emitter<PostListState> emit,
  ) async {
    // 1. 현재 상태가 이미 로딩 중인지 확인하여 중복 요청 방지
    if (state is PostListLoadInProgress) return;

    // 2. 현재 또는 이전 데이터 모델을 가져옴
    final currentModel = state.currentOrPreviousData;

    // 3. 데이터가 전혀 없거나, 이미 마지막 페이지라면 추가 로드하지 않음
    if (currentModel == null || currentModel.hasReachedMax) return;

    emit(PostListLoadInProgress(prevData: currentModel));

    await Future.delayed(const Duration(seconds: 1));

    final result = await _getPostsUseCase(
      GetPostsParams(offset: currentModel.posts.length, limit: _pageSize),
    );

    result.fold(
      (failure) =>
          emit(PostListLoadFailure(failure: failure, prevData: currentModel)),
      (newPosts) {
        emit(
          PostListLoadSuccess(
            data: currentModel.copyWith(
              posts: currentModel.posts + newPosts,
              hasReachedMax: newPosts.length < _pageSize,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onPostListRefreshed(
    PostListRefreshed event,
    Emitter<PostListState> emit,
  ) async {
    add(PostListFetched());
  }

  Future<void> _onPostLikeToggled(
    PostLikeToggled event,
    Emitter<PostListState> emit,
  ) async {
    // 1. 현재 또는 이전 데이터가 있는지 확인
    final currentModel = state.currentOrPreviousData;
    // 1-1. 데이터가 전혀 없으면 아무 것도 하지 않음
    if (currentModel == null) return;

    final originalPost = event.post;
    final originalList = currentModel.posts;
    final originalIndex = originalList.indexWhere(
      (p) => p.postId == originalPost.postId,
    );
    if (originalIndex == -1) return;

    // 2. Optimistic Update: UI에 즉시 반영
    final optimisticPost = originalPost.copyWith(
      currentUserLiked: !originalPost.currentUserLiked,
      likesCount: originalPost.currentUserLiked
          ? originalPost.likesCount - 1
          : originalPost.likesCount + 1,
    );
    final optimisticList = List<PostDisplay>.from(originalList);
    optimisticList[originalIndex] = optimisticPost;

    // 이벤트 시작 시 이전 에러를 명시적으로 null로 초기화
    emit(
      PostListLoadSuccess(
        data: currentModel.copyWith(transientFailure: () => null),
      ),
    );

    // 현재 상태가 Failure였더라도, 낙관적 업데이트가 적용된 Success 상태로 UI를 전환
    emit(
      PostListLoadSuccess(data: currentModel.copyWith(posts: optimisticList)),
    );

    await Future.delayed(const Duration(seconds: 1));

    // 3. 서버에 실제 요청
    final result = await _toggleLikeUseCase(originalPost.postId);

    // 4. 결과 처리
    result.fold(
      (failure) {
        // 실패 시: 원래 상태(originalList)로 롤백된 데이터와 함께 '실패' 정보를 담아 emit
        // 사용자가 즉시 다시 시도할 수 있도록 Succss 상태는 유지
        print('failed to toggle');
        emit(
          PostListLoadSuccess(
            data: currentModel.copyWith(
              posts: originalList,
              transientFailure: () => failure,
            ),
          ),
        );
      },
      (likeResult) {
        // 성공 시: 서버가 보내준 최종 데이터로 UI 보정
        final authoritativePost = originalPost.copyWith(
          currentUserLiked: likeResult.liked,
          likesCount: likeResult.likesCount,
        );
        final finalList = List<PostDisplay>.from(optimisticList);
        finalList[originalIndex] = authoritativePost;
        emit(
          PostListLoadSuccess(data: currentModel.copyWith(posts: finalList)),
        );

        _postEventBus.add(PostUpdatedDispatched(post: authoritativePost));
      },
    );
  }

  void _onPostListNewPostPrepended(
    PostListNewPostPrepended event,
    Emitter<PostListState> emit,
  ) {
    if (state is PostListLoadSuccess) {
      final currentModel = (state as PostListLoadSuccess).data;
      final updatedPosts = [event.post, ...currentModel.posts];
      emit(
        PostListLoadSuccess(data: currentModel.copyWith(posts: updatedPosts)),
      );
    }
  }

  void _onPostListScrollToTopRequested(
    PostListScrollToTopRequested event,
    Emitter<PostListState> emit,
  ) {
    if (state is PostListLoadSuccess) {
      final currentModel = (state as PostListLoadSuccess).data;
      emit(
        PostListLoadSuccess(
          data: currentModel.copyWith(
            // ✨ 고유한 ID를 생성하여 상태를 변경하고 리스너가 감지하도록 함
            scrollToTopEventId: () => DateTime.now().millisecondsSinceEpoch,
          ),
        ),
      );
    }
  }

  void _onPostListScrollEventConsumed(
    PostListScrollEventConsumed event,
    Emitter<PostListState> emit,
  ) {
    if (state is PostListLoadSuccess) {
      final currentModel = (state as PostListLoadSuccess).data;
      emit(
        PostListLoadSuccess(
          data: currentModel.copyWith(scrollToTopEventId: () => null),
        ),
      );
    }
  }

  void _onPostBusEventReceived(
    _PostBusEventReceived event,
    Emitter<PostListState> emit,
  ) {
    final currentModel = state.currentOrPreviousData;
    if (currentModel == null) return;

    // event의 type을 check 해서 (PostCreatedDispatched, PostUpdatedDispatched,
    // PostDeletedDispatched) Post List를 update 함
    switch (event.event) {
      case PostCreatedDispatched(post: final newPost):
        final newList = [newPost, ...currentModel.posts];
        emit(PostListLoadSuccess(data: currentModel.copyWith(posts: newList)));

      case PostUpdatedDispatched(post: final updatedPost):
        final newList = currentModel.posts.map((p) {
          return p.postId == updatedPost.postId ? updatedPost : p;
        }).toList();
        emit(PostListLoadSuccess(data: currentModel.copyWith(posts: newList)));

      case PostDeletedDispatched(postId: final deletedPostId):
        final newList = currentModel.posts
            .where((p) => p.postId != deletedPostId)
            .toList();
        emit(PostListLoadSuccess(data: currentModel.copyWith(posts: newList)));
    }
  }

  void _onProfileBusEventReceived(
    _ProfileBusEventReceived event,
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

    emit(PostListLoadSuccess(data: currentModel.copyWith(posts: newPosts)));
  }

  @override
  Future<void> close() {
    _postEventBusSubscription?.cancel();
    _profileEventBusSubscription?.cancel();
    return super.close();
  }
}
