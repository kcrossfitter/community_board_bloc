import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/sealed_class_state.dart';
import '../../../domain/entities/comment_display.dart';
import '../../../domain/usecases/create_comment_usecase.dart';
import '../../../domain/usecases/delete_comment_usecase.dart';
import '../../../domain/usecases/get_comments_usecase.dart';
import '../../../domain/usecases/get_post_detail_usecase.dart';
import '../../../domain/usecases/update_comment_usecase.dart';
import '../../../../../core/domain/bus/post_event_bus.dart';

part 'comment_list_event.dart';
part 'comment_list_state.dart';

const _commentPageSize = 10;

@injectable
class CommentListBloc extends Bloc<CommentListEvent, CommentListState> {
  CommentListBloc({
    required GetCommentsUseCase getCommentsUseCase,
    required CreateCommentUseCase createCommentUseCase,
    required DeleteCommentUseCase deleteCommentUseCase,
    required UpdateCommentUseCase updateCommentUseCase,
    required GetPostDetailUseCase getPostDetailUseCase,
    required PostEventBus postEventBus,
  }) : _getCommentsUseCase = getCommentsUseCase,
       _createCommentUseCase = createCommentUseCase,
       _deleteCommentUseCase = deleteCommentUseCase,
       _updateCommentUseCase = updateCommentUseCase,
       _getPostDetailUseCase = getPostDetailUseCase,
       _postEventBus = postEventBus,
       super(const CommentListInitial()) {
    on<CommentListFetched>(_onCommentListFetched);
    on<CommentListNextPageFetched>(_onCommentListNextPageFetched);
    on<CommentAdded>(_onCommentAdded);
    on<CommentDeleted>(_onCommentDeleted);
    on<CommentEdited>(_onCommentEdited);
  }

  final GetCommentsUseCase _getCommentsUseCase;
  final CreateCommentUseCase _createCommentUseCase;
  final DeleteCommentUseCase _deleteCommentUseCase;
  final UpdateCommentUseCase _updateCommentUseCase;
  final GetPostDetailUseCase _getPostDetailUseCase;
  final PostEventBus _postEventBus;

  Future<void> _onCommentListFetched(
    CommentListFetched event,
    Emitter<CommentListState> emit,
  ) async {
    emit(CommentListLoadInProgress(prevData: state.currentOrPreviousData));

    final result = await _getCommentsUseCase(
      GetCommentsParams(postId: event.postId, offset: 0),
    );
    // print('postId: ${event.postId}');

    result.fold(
      (failure) => emit(
        CommentListLoadFailure(
          failure: failure,
          prevData: state.currentOrPreviousData,
        ),
      ),
      (comments) {
        // print('comments: $comments');
        emit(
          CommentListLoadSuccess(
            data: CommentListStateModel(
              comments: comments,
              hasReachedMax: comments.length < _commentPageSize,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onCommentListNextPageFetched(
    CommentListNextPageFetched event,
    Emitter<CommentListState> emit,
  ) async {
    if (state is CommentListLoadInProgress) return;
    final currentModel = state.currentOrPreviousData;
    if (currentModel == null || currentModel.hasReachedMax) return;

    emit(CommentListLoadInProgress(prevData: currentModel));

    await Future.delayed(const Duration(seconds: 1));

    final result = await _getCommentsUseCase(
      GetCommentsParams(
        postId: event.postId,
        offset: currentModel.comments.length,
        limit: _commentPageSize,
      ),
    );

    result.fold(
      (failure) => emit(
        CommentListLoadFailure(failure: failure, prevData: currentModel),
      ),
      (newComments) => emit(
        CommentListLoadSuccess(
          data: currentModel.copyWith(
            comments: currentModel.comments + newComments,
            hasReachedMax: newComments.length < _commentPageSize,
          ),
        ),
      ),
    );
  }

  Future<void> _onCommentAdded(
    CommentAdded event,
    Emitter<CommentListState> emit,
  ) async {
    final currentModel = state.currentOrPreviousData;
    if (currentModel == null) return;

    // 1. 제출 시작 상태로 변경하고 이전 에러 초기화
    emit(
      CommentListLoadSuccess(
        data: currentModel.copyWith(
          isSubmitting: true,
          transientFailure: () => null,
        ),
      ),
    );

    final result = await _createCommentUseCase(
      CreateCommentParams(postId: event.postId, content: event.content),
    );

    await result.fold(
      (failure) {
        // 2. 실패 시: 현재 데이터는 유지하면서, transientFailure를 통해 에러 전달

        emit(
          CommentListLoadSuccess(
            data: currentModel.copyWith(
              transientFailure: () => failure,
              isSubmitting: false,
            ),
          ),
        );
      },
      (newComment) async {
        // 3. 성공 시:
        // 3-1 기존 목록의 맨 앞에 새 댓글 추가
        final updatedComments = [newComment, ...currentModel.comments];
        emit(
          CommentListLoadSuccess(
            data: currentModel.copyWith(
              comments: updatedComments,
              isSubmitting: false,
            ),
          ),
        );

        // 3-2. 게시물의 댓글 수 업데이트를 위해 PostEventBus에 이벤트 전달
        final postResult = await _getPostDetailUseCase(event.postId);
        postResult.fold(
          (l) => null, // 실패하면 전파는 포기
          (updatedPost) {
            _postEventBus.add(PostUpdatedDispatched(post: updatedPost));
          },
        );
      },
    );
  }

  Future<void> _onCommentDeleted(
    CommentDeleted event,
    Emitter<CommentListState> emit,
  ) async {
    // 1. 현재 또는 이전 데이터가 있는지 확인
    final currentModel = state.currentOrPreviousData;
    if (currentModel == null) return;

    final result = await _deleteCommentUseCase(event.commentId);

    await result.fold(
      (failure) {
        emit(CommentListLoadFailure(failure: failure, prevData: currentModel));
      },
      (_) async {
        final postResult = await _getPostDetailUseCase(event.postId);
        postResult.fold((l) => null, (updatedPost) {
          _postEventBus.add(PostUpdatedDispatched(post: updatedPost));
        });

        final updatedComments = List<CommentDisplay>.from(currentModel.comments)
          ..removeWhere((c) => c.id == event.commentId);

        emit(
          CommentListLoadSuccess(
            data: currentModel.copyWith(comments: updatedComments),
          ),
        );
      },
    );
  }

  Future<void> _onCommentEdited(
    CommentEdited event,
    Emitter<CommentListState> emit,
  ) async {
    final currentModel = state.currentOrPreviousData;
    if (currentModel == null) return;

    // [TODO:] 수정 중 로딩 상태 처리 (예: 다이얼로그 내부에 인디케이터 표시)

    final result = await _updateCommentUseCase(
      UpdateCommentParams(
        commentId: event.commentId,
        newContent: event.newContent,
      ),
    );

    result.fold(
      (failure) {
        emit(
          CommentListLoadSuccess(
            data: currentModel.copyWith(transientFailure: () => failure),
          ),
        );
      },
      (updatedComment) {
        final updatedList = currentModel.comments.map((comment) {
          return comment.id == updatedComment.id ? updatedComment : comment;
        }).toList();

        emit(
          CommentListLoadSuccess(
            data: currentModel.copyWith(
              comments: updatedList,
              transientFailure: () => null,
            ),
          ),
        );
      },
    );
  }
}
