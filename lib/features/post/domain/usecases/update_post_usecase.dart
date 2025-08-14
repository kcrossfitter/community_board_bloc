import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_display.dart';
import '../repositories/post_repository.dart';

class UpdatePostParams extends Equatable {
  const UpdatePostParams({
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
  List<Object?> get props {
    return [originalPost, newTitle, newContent, newImageFile, imageWasRemoved];
  }
}

@injectable
class UpdatePostUseCase implements UseCase<PostDisplay, UpdatePostParams> {
  UpdatePostUseCase({required PostRepository postRepository})
    : _postRepository = postRepository;

  final PostRepository _postRepository;

  @override
  Future<Either<Failure, PostDisplay>> call(UpdatePostParams params) async {
    try {
      String? finalImageUrl = params.originalPost.imageUrl;

      // --- 이미지 처리 로직 (UseCase가 직접 수행) ---
      // 시나리오 1: 새 이미지로 교체
      if (params.newImageFile != null) {
        // 기존 이미지가 있었다면 폴더 삭제부터
        if (params.originalPost.imageUrl != null) {
          await _postRepository.deletePostFolder(
            postId: params.originalPost.postId,
          );
        }
        // 새 이미지 업로드
        final uploadResult = await _postRepository.uploadPostImage(
          image: params.newImageFile!,
          postId: params.originalPost.postId,
        );
        // 실패 시 에러를 던지고, 성공 시 URL을 할당
        finalImageUrl = uploadResult.getOrElse((failure) => throw failure);
      }
      // 시나리오 2: 기존 이미지 제거
      else if (params.imageWasRemoved && params.originalPost.imageUrl != null) {
        await _postRepository.deletePostFolder(
          postId: params.originalPost.postId,
        );
        finalImageUrl = null;
      }

      // --- 최종 DB 업데이트 ---
      return await _postRepository.updatePost(
        postId: params.originalPost.postId,
        title: params.newTitle,
        content: params.newContent,
        imageUrl: finalImageUrl,
      );
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}

// import 'package:equatable/equatable.dart';
// import 'package:fpdart/fpdart.dart';

// import '../../../../core/errors/failures.dart';
// import '../../../../core/usecase/usecase.dart';
// import '../entities/post_display.dart';
// import '../repositories/post_repository.dart';

// class UpdatePostParams extends Equatable {
//   const UpdatePostParams({
//     required this.postId,
//     required this.title,
//     required this.content,
//     this.imageUrl,
//   });

//   final String postId;
//   final String title;
//   final String content;
//   final String? imageUrl;

//   @override
//   List<Object?> get props => [postId, title, content, imageUrl];
// }

// class UpdatePostUseCase
//     implements UseCase<PostDisplay, UpdatePostParams> {
//   UpdatePostUseCase({required PostRepository postRepository})
//     : _postRepository = postRepository;

//   final PostRepository _postRepository;

//   @override
//   Future<Either<Failure, PostDisplay>> call(
//     UpdatePostParams params,
//   ) async {
//     return await _postRepository.updatePost(
//       postId: params.postId,
//       title: params.title,
//       content: params.content,
//       imageUrl: params.imageUrl,
//     );
//   }
// }
