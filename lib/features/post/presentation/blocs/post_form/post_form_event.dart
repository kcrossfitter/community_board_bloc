part of 'post_form_bloc.dart';

sealed class PostFormEvent extends Equatable {
  const PostFormEvent();

  @override
  List<Object?> get props => [];
}

/// 게시물 생성 요청 이벤트
/// title, content, nullable imageFile
final class PostSubmitted extends PostFormEvent {
  const PostSubmitted({
    required this.title,
    required this.content,
    this.imageFile,
  });

  final String title;
  final String content;
  final File? imageFile;

  @override
  List<Object?> get props => [title, content, imageFile];
}

/// edit mode 일 때 폼을 채우기 위해 post 관련 내용을 request 할 때 사용
/// postId로 충분
final class PostFormPrefilled extends PostFormEvent {
  const PostFormPrefilled({required this.postId});

  final String postId;

  @override
  List<Object?> get props => [postId];
}

/// 게시물 수정 요청 이벤트
/// 수정하고자 하는 post의 원래 데이터: originalPost
/// newTitle, newContent, nullable newImageFile
/// imageWasRemoved: 원래 post의 image가 삭제되었는지에 대한 flag
final class PostEdited extends PostFormEvent {
  const PostEdited({
    required this.originalPost,
    required this.newTitle,
    required this.newContent,
    this.newImageFile,
    this.imageWasRemoved = false,
  });

  final PostDisplay originalPost;
  final String newTitle;
  final String newContent;
  final File? newImageFile;
  final bool imageWasRemoved;

  @override
  List<Object?> get props => [
    originalPost,
    newTitle,
    newContent,
    newImageFile,
    imageWasRemoved,
  ];
}
