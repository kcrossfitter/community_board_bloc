import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/sealed_class_state.dart';
import '../../../domain/entities/post_display.dart';
import '../../../domain/usecases/create_post_usecase.dart';
import '../../../domain/usecases/get_post_detail_usecase.dart';
import '../../../domain/usecases/update_post_usecase.dart';
import '../../../domain/usecases/upload_post_image_usecase.dart';
import '../../../../../core/domain/bus/post_event_bus.dart';

part 'post_form_event.dart';
part 'post_form_state.dart';

@injectable
class PostFormBloc extends Bloc<PostFormEvent, PostFormState> {
  PostFormBloc({
    required CreatePostUseCase createPostUseCase,
    required UpdatePostUseCase updatePostUseCase,
    required UploadPostImageUseCase uploadPostImageUseCase,
    required GetPostDetailUseCase getPostDetailUseCase,
    required PostEventBus postEventBus,
  }) : _createPostUseCase = createPostUseCase,
       _updatePostUseCase = updatePostUseCase,
       _uploadPostImageUseCase = uploadPostImageUseCase,
       _getPostDetailUseCase = getPostDetailUseCase,
       _postEventBus = postEventBus,
       super(const PostFormInitial()) {
    on<PostFormPrefilled>(_onPostFormPrefilled);
    on<PostSubmitted>(_onPostSubmitted);
    on<PostEdited>(_onPostEdited);
  }

  final CreatePostUseCase _createPostUseCase;
  final UpdatePostUseCase _updatePostUseCase;
  final UploadPostImageUseCase _uploadPostImageUseCase;
  final GetPostDetailUseCase _getPostDetailUseCase;
  final PostEventBus _postEventBus;

  /// 새로운 post를 create 할 때 사용하는 event handler
  Future<void> _onPostSubmitted(
    PostSubmitted event,
    Emitter<PostFormState> emit,
  ) async {
    emit(const PostFormLoadInProgress());
    // postId는 PostFormBloc에서 생성
    final postId = const Uuid().v4();
    // image가 포함된 post일 경우 upload된 이미지의 url을 저장할 변수
    String? imageUrl;

    /// 1. imageFile이 null이 아니면 이미지가 포함된 post
    ///    imageFile을 storage에 upload해서 imageUrl을 리턴 받음
    if (event.imageFile != null) {
      final uploadResult = await _uploadPostImageUseCase(
        UploadPostImageParams(image: event.imageFile!, postId: postId),
      );
      // image가 포함된 post이므로 image upload 실패 시 새로운 post를 create 하는
      // 작업 중단
      final success = uploadResult.fold(
        (failure) {
          emit(PostFormLoadFailure(failure: failure));
          return false;
        },
        (url) {
          imageUrl = url;
          return true;
        },
      );
      if (!success) return;
    }

    /// 새로운 post를 생성
    final createResult = await _createPostUseCase(
      CreatePostParams(
        postId: postId,
        title: event.title,
        content: event.content,
        imageUrl: imageUrl,
      ),
    );

    createResult.fold(
      (failure) {
        emit(PostFormLoadFailure(failure: failure));
      },

      /// 새로운 post 생성 성공
      (newPost) {
        _postEventBus.add(PostCreatedDispatched(post: newPost));
        emit(PostFormLoadSuccess(data: newPost));
      },
    );
  }

  // edit mode 일 때 form을 채우기 위해 필요한 데이터를 가지고 오기 위해 사용하는 event handler
  Future<void> _onPostFormPrefilled(
    PostFormPrefilled event,
    Emitter<PostFormState> emit,
  ) async {
    // 먼저 LoadingIndicator 표시를 위해 state를 PstFormLoadInProgress로 변환
    emit(const PostFormLoadInProgress());
    // PostDetailUseCase 호출
    final result = await _getPostDetailUseCase(event.postId);
    result.fold(
      (failure) => emit(PostFormLoadFailure(failure: failure)),
      // 성공 시, 가져온 데이터로 Success 상태를 만들어 UI가 폼을 채우도록 함
      (post) => emit(PostFormLoadSuccess(data: post)),
    );
  }

  Future<void> _onPostEdited(
    PostEdited event,
    Emitter<PostFormState> emit,
  ) async {
    emit(const PostFormLoadInProgress());
    final result = await _updatePostUseCase(
      UpdatePostParams(
        originalPost: event.originalPost,
        newTitle: event.newTitle,
        newContent: event.newContent,
        newImageFile: event.newImageFile,
        imageWasRemoved: event.imageWasRemoved,
      ),
    );

    result.fold((failure) => emit(PostFormLoadFailure(failure: failure)), (
      updatedPost,
    ) {
      _postEventBus.add(PostUpdatedDispatched(post: updatedPost));
      emit(PostFormLoadSuccess(data: updatedPost));
    });
  }
}
