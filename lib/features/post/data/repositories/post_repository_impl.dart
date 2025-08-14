import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/comment_display.dart';
import '../../domain/entities/like_result.dart';
import '../../domain/entities/post_display.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_remote_data_source.dart';

@LazySingleton(as: PostRepository)
class PostRepositoryImpl implements PostRepository {
  PostRepositoryImpl({required PostRemoteDataSource postRemoteDataSource})
    : _postRemoteDataSource = postRemoteDataSource;

  final PostRemoteDataSource _postRemoteDataSource;

  @override
  Future<Either<Failure, List<PostDisplay>>> getPosts({
    required int offset,
    required int limit,
  }) async {
    try {
      final posts = await _postRemoteDataSource.getPosts(
        offset: offset,
        limit: limit,
      );
      return Right(posts);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, PostDisplay>> createPost({
    required String postId,
    required String title,
    required String content,
    String? imageUrl,
  }) async {
    try {
      final post = await _postRemoteDataSource.createPost(
        postId: postId,
        title: title,
        content: content,
        imageUrl: imageUrl,
      );

      return Right(post);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.message));
    }
  }
  // @override
  // Future<Either<Failure, void>> createPost({
  //   required String postId,
  //   required String title,
  //   required String content,
  //   String? imageUrl,
  // }) async {
  //   try {
  //     await _postRemoteDataSource.createPost(
  //       postId: postId,
  //       title: title,
  //       content: content,
  //       imageUrl: imageUrl,
  //     );

  //     return const Right(null);
  //   } on AuthenticationException catch (e) {
  //     return Left(AuthenticationFailure(message: e.message));
  //   } on PermissionException catch (e) {
  //     return Left(PermissionFailure(message: e.message));
  //   } on DatabaseException catch (e) {
  //     return Left(ServerFailure(message: e.message));
  //   } on NetworkException catch (e) {
  //     return Left(NetworkFailure(message: e.message));
  //   } on UnknownException catch (e) {
  //     return Left(UnknownFailure(message: e.toString()));
  //   }
  // }

  @override
  Future<Either<Failure, String>> uploadPostImage({
    required File image,
    required String postId,
  }) async {
    try {
      final imageUrl = await _postRemoteDataSource.uploadPostImage(
        image: image,
        postId: postId,
      );
      return Right(imageUrl);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on StorageServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PostDisplay>> getPostDetail({
    required String postId,
  }) async {
    try {
      final post = await _postRemoteDataSource.getPostDetail(postId: postId);
      return Right(post);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: 'Database error: ${e.message}'));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CommentDisplay>>> getComments({
    required String postId,
    required int offset,
    required int limit,
  }) async {
    try {
      final comments = await _postRemoteDataSource.getComments(
        postId: postId,
        offset: offset,
        limit: limit,
      );
      return Right(comments);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, LikeResult>> toggleLike({
    required String postId,
  }) async {
    try {
      final likeResult = await _postRemoteDataSource.toggleLike(postId: postId);
      return Right(likeResult);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, CommentDisplay>> createComment({
    required String postId,
    required String content,
  }) async {
    try {
      final newComment = await _postRemoteDataSource.createComment(
        postId: postId,
        content: content,
      );
      return Right(newComment);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
  // @override
  // Future<Either<Failure, void>> createComment({
  //   required String postId,
  //   required String content,
  // }) async {
  //   try {
  //     await _postRemoteDataSource.createComment(
  //       postId: postId,
  //       content: content,
  //     );
  //     return const Right(null);
  //   } on AuthenticationException catch (e) {
  //     return Left(AuthenticationFailure(message: e.message));
  //   } on PermissionException catch (e) {
  //     return Left(PermissionFailure(message: e.message));
  //   } on DatabaseException catch (e) {
  //     return Left(ServerFailure(message: e.message));
  //   } on NetworkException catch (e) {
  //     return Left(NetworkFailure(message: e.message));
  //   } on UnknownException catch (e) {
  //     return Left(UnknownFailure(message: e.toString()));
  //   }
  // }

  @override
  Future<Either<Failure, void>> deleteComment({
    required String commentId,
  }) async {
    try {
      await _postRemoteDataSource.deleteComment(commentId: commentId);
      return const Right(null);
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CommentDisplay>> updateComment({
    required String commentId,
    required String newContent,
  }) async {
    try {
      final updatedComment = await _postRemoteDataSource.updateComment(
        commentId: commentId,
        newContent: newContent,
      );
      return Right(updatedComment);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePost({required String postId}) async {
    try {
      await _postRemoteDataSource.deletePost(postId: postId);
      return const Right(null);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deletePostFolder({
    required String postId,
  }) async {
    try {
      // 이 작업은 실패하더라도 전체 삭제 흐름에 큰 영향을 주지 않으므로,
      // 에러를 반환하기보다 성공(Right)으로 처리하고 내부적으로 로그만 남길 수 있습니다.
      // print('PostRepository.deletePostFolder: (postId: $postId)');
      await _postRemoteDataSource.deletePostFolder(postId: postId);
      return const Right(null);
    } catch (e) {
      // 여기서는 어떤 에러가 발생하든 Right(null)을 반환하여
      // DB 레코드 삭제 후의 흐름이 중단되지 않도록 합니다.
      print('deletePostFolder failed, but proceeding: $e');
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, PostDisplay>> updatePost({
    required String postId,
    required String title,
    required String content,
    String? imageUrl,
  }) async {
    try {
      final updatedPost = await _postRemoteDataSource.updatePost(
        postId: postId,
        title: title,
        content: content,
        imageUrl: imageUrl,
      );
      return Right(updatedPost);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<PostDisplay>>> getMyPosts({
    required String userId,
    required int offset,
    required int limit,
  }) async {
    try {
      final posts = await _postRemoteDataSource.getMyPosts(
        userId: userId,
        offset: offset,
        limit: limit,
      );
      return Right(posts);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on DatabaseException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.message));
    }
  }
}
