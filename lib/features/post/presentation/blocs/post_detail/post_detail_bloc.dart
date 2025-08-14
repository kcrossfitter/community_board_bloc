import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/sealed_class_state.dart';
import '../../../domain/entities/post_display.dart';
import '../../../domain/usecases/delete_post_folder_usecase.dart';
import '../../../domain/usecases/delete_post_usecase.dart';
import '../../../domain/usecases/get_post_detail_usecase.dart';
import '../../../domain/usecases/toggle_like_usecase.dart';
import '../../../../../core/domain/bus/post_event_bus.dart';

part 'post_detail_event.dart';
part 'post_detail_state.dart';

@injectable
class PostDetailBloc extends Bloc<PostDetailEvent, PostDetailState> {
  PostDetailBloc({
    required GetPostDetailUseCase getPostDetailUseCase,
    required ToggleLikeUseCase toggleLikeUseCase,
    required DeletePostUseCase deletePostUseCase,
    required DeletePostFolderUseCase deletePostFolderUseCase,
    required PostEventBus postEventBus,
  }) : _getPostDetailUseCase = getPostDetailUseCase,
       _toggleLikeUseCase = toggleLikeUseCase,
       _deletePostUseCase = deletePostUseCase,
       _deletePostFolderUseCase = deletePostFolderUseCase,
       _postEventBus = postEventBus,
       super(const PostDetailInitial()) {
    on<PostDetailFetched>(_onPostDetailFetched);
    on<PostDetailLikeToggled>(_onPostDetailLikeToggled);
    on<PostDeleted>(_onPostDeleted);
    on<_PostUpdatedFromBus>(_onPostUpdatedFromBus);

    _postEventBusSubscription = _postEventBus.stream.listen((event) {
      // 이벤트 버스에서 받은 post의 ID가 자신의 ID와 같으면
      if (event is PostUpdatedDispatched) {
        if (state.currentOrPreviousData?.postId == event.post.postId) {
          add(_PostUpdatedFromBus(post: event.post));
        }
      }
    });
  }

  final GetPostDetailUseCase _getPostDetailUseCase;
  final ToggleLikeUseCase _toggleLikeUseCase;
  final DeletePostUseCase _deletePostUseCase;
  final DeletePostFolderUseCase _deletePostFolderUseCase;
  final PostEventBus _postEventBus;
  StreamSubscription<PostBusEvent>? _postEventBusSubscription;

  Future<void> _onPostDetailFetched(
    PostDetailFetched event,
    Emitter<PostDetailState> emit,
  ) async {
    emit(const PostDetailLoadInProgress());

    final result = await _getPostDetailUseCase(event.postId);

    result.fold(
      (failure) => emit(PostDetailLoadFailure(failure: failure)),
      (post) => emit(PostDetailLoadSuccess(data: post)),
    );
  }

  Future<void> _onPostDetailLikeToggled(
    PostDetailLikeToggled event,
    Emitter<PostDetailState> emit,
  ) async {
    // // 1. 현재 또는 이전 데이터가 있는지 확인
    // final currentModel = state.currentOrPreviousData;
    // // 1-1. 데이터가 전혀 없으면 아무 것도 하지 않음
    // if (currentModel == null) return;
    if (state is! PostDetailLoadSuccess) return;
    final currentState = state as PostDetailLoadSuccess;

    final originalPost = currentState.data;

    // 2. Optimistic Update: UI에 즉시 반영
    final optimisticPost = originalPost.copyWith(
      currentUserLiked: !originalPost.currentUserLiked,
      likesCount: originalPost.currentUserLiked
          ? originalPost.likesCount - 1
          : originalPost.likesCount + 1,
    );

    emit(PostDetailLoadSuccess(data: optimisticPost));

    // 3. 서버에 실제 요청
    final result = await _toggleLikeUseCase(originalPost.postId);

    // 4. 결과 처리
    result.fold(
      (failure) {
        // 실패 시: 원래 상태(originalList)로 롤백된 데이터와 함께 '실패' 정보를 담아 emit
        // 사용자가 즉시 다시 시도할 수 있도록 Succss 상태는 유지
        emit(PostDetailLoadSuccess(data: originalPost));
      },
      (likeResult) {
        // 성공 시: 서버가 보내준 최종 데이터로 UI 보정
        final authoritativePost = originalPost.copyWith(
          currentUserLiked: likeResult.liked,
          likesCount: likeResult.likesCount,
        );
        emit(PostDetailLoadSuccess(data: authoritativePost));

        // post에 like/unlike하면 PostPage, SearchPage, MyProfilePage에 표시된
        // PostCard의 like/unlike에 반영이 되어야 함
        // 그래서 PostUpdatedDispatched event를 dispatch 함
        _postEventBus.add(PostUpdatedDispatched(post: authoritativePost));
      },
    );
  }

  Future<void> _onPostDeleted(
    PostDeleted event,
    Emitter<PostDetailState> emit,
  ) async {
    if (state is! PostDetailLoadSuccess) return;
    final post = (state as PostDetailLoadSuccess).data;

    final result = await _deletePostUseCase(post.postId);

    result.fold(
      (failure) {
        // 실패 시 prevData를 포함하여 emit
        emit(PostDetailLoadFailure(failure: failure, prevData: post));
      },
      (_) {
        // DB 레코드 삭제 성공 후, 스토리지의 관련 폴더도 삭제
        if (post.imageUrl != null) {
          _deletePostFolderUseCase(post.postId);
        }
        // EventBus를 통해 앱 전역에 삭제 사실을 알림
        _postEventBus.add(PostDeletedDispatched(postId: post.postId));

        // UI(page)가 pop() 할 수 있도록 별도의 성공 상태 emit
        emit(const PostDetailInitial());
      },
    );
  }

  void _onPostUpdatedFromBus(
    _PostUpdatedFromBus event,
    Emitter<PostDetailState> emit,
  ) {
    // 이벤트 버스로부터 받은 최신 post 정보로 상태를 갱신
    emit(PostDetailLoadSuccess(data: event.post));
  }

  @override
  Future<void> close() {
    _postEventBusSubscription?.cancel();
    return super.close();
  }
}
