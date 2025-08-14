import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/comment_display_model.dart';
import '../models/like_result_model.dart';
import '../models/post_display_model.dart';
import 'post_remote_data_source.dart';

@LazySingleton(as: PostRemoteDataSource)
class SupabasePostRemoteDataSource implements PostRemoteDataSource {
  SupabasePostRemoteDataSource({required SupabaseClient supabaseClient})
    : _supabaseClient = supabaseClient;

  final SupabaseClient _supabaseClient;

  @override
  Future<List<PostDisplayModel>> getPosts({
    required int offset,
    required int limit,
  }) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }
      final to = offset + limit - 1;

      final postMaps = await _supabaseClient
          .from(Views.postDisplayView)
          .select()
          .order('post_created_at', ascending: false)
          .range(offset, to);
      return postMaps.map((p) => PostDisplayModel.fromJson(p)).toList();
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<PostDisplayModel> createPost({
    required String postId,
    required String title,
    required String content,
    String? imageUrl,
  }) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      final result = await _supabaseClient
          .rpc(
            DBFunctions.createPostAndReturnPostDisplayView,
            params: {
              'p_post_id': postId,
              'p_title': title,
              'p_content': content,
              'p_image_url': imageUrl,
            },
          )
          .single();

      return PostDisplayModel.fromJson(result);
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      if (e.code == 'PGRST116') {
        throw NotFoundException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }
  // @override
  // Future<void> createPost({
  //   required String postId,
  //   required String title,
  //   required String content,
  //   String? imageUrl,
  // }) async {
  //   try {
  //     // 1. 이 클래스만이 알고 있는 _supabaseClient를 사용하여 현재 사용자 ID를 가져옵니다.
  //     // 1. Get the current user ID using _supabaseClient, which only this class knows.
  //     final authorId = _supabaseClient.auth.currentUser?.id;
  //     if (authorId == null) {
  //       throw const AuthenticationException(
  //         message: 'User is not authenticated.',
  //       );
  //     }

  //     final postData = {
  //       'id': postId,
  //       'author_id': authorId, // 여기서 직접 얻은 ID를 사용
  //       'title': title,
  //       'content': content,
  //       'image_url': imageUrl,
  //     };

  //     await _supabaseClient.from(Tables.posts).insert(postData);
  //   } on AuthenticationException {
  //     rethrow;
  //   } on PostgrestException catch (e) {
  //     if (e.code == '42501') {
  //       throw PermissionException(message: e.message);
  //     }
  //     throw DatabaseException(message: e.message);
  //   } on SocketException {
  //     throw const NetworkException();
  //   } catch (e) {
  //     throw UnknownException(message: e.toString());
  //   }
  // }

  @override
  Future<String> uploadPostImage({
    required File image,
    required String postId,
  }) async {
    try {
      final userId = _supabaseClient.auth.currentUser?.id;
      if (userId == null) {
        throw const AuthenticationException(
          message: 'User not authenticated for image upload.',
        );
      }

      final imageExtension = image.path.split('.').last.toLowerCase();
      final imageFileName = '${const Uuid().v4()}.$imageExtension';
      final imagePath = 'public/$userId/$postId/$imageFileName';

      await _supabaseClient.storage
          .from(Storage.postImages)
          .upload(imagePath, image);

      final imageUrl = _supabaseClient.storage
          .from(Storage.postImages)
          .getPublicUrl(imagePath);

      return imageUrl;
    } on AuthenticationException {
      rethrow;
    } on StorageException catch (e) {
      throw StorageServerException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<PostDisplayModel> getPostDetail({required String postId}) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      final postDisplayModelMap = await _supabaseClient
          .from(Views.postDisplayView)
          .select()
          .eq('post_id', postId)
          .single();

      return PostDisplayModel.fromJson(postDisplayModelMap);
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      if (e.code == 'PGRST116') {
        throw NotFoundException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<List<CommentDisplayModel>> getComments({
    required String postId,
    required int offset,
    required int limit,
  }) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      final to = offset + limit - 1;

      final commentMaps = await _supabaseClient
          .from(Views.commentDisplayView)
          .select()
          .eq('post_id', postId)
          .range(offset, to);
      return commentMaps
          .map((map) => CommentDisplayModel.fromJson(map))
          .toList();
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<LikeResultModel> toggleLike({required String postId}) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }
      final result = await _supabaseClient.rpc(
        DBFunctions.handleLike,
        params: {'p_post_id': postId},
      );
      return LikeResultModel.fromJson(result as Map<String, dynamic>);
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<CommentDisplayModel> createComment({
    required String postId,
    required String content,
  }) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User not authenticated for creating comment.',
        );
      }

      final result = await _supabaseClient
          .rpc(
            DBFunctions.createCommentAndReturnCommentDisplayView,
            params: {'p_post_id': postId, 'p_content': content},
          )
          .single();

      return CommentDisplayModel.fromJson(result);
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      if (e.code == 'PGRST116') {
        throw NotFoundException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }
  // @override
  // Future<void> createComment({
  //   required String postId,
  //   required String content,
  // }) async {
  //   try {
  //     final userId = _supabaseClient.auth.currentUser?.id;
  //     if (userId == null) {
  //       throw const AuthenticationException(
  //         message: 'User not authenticated for creating comment.',
  //       );
  //     }

  //     await _supabaseClient.from(Tables.comments).insert({
  //       'post_id': postId,
  //       'content': content,
  //       'user_id': userId,
  //     });
  //   } on AuthenticationException {
  //     rethrow;
  //   } on PostgrestException catch (e) {
  //     if (e.code == '42501') {
  //       throw PermissionException(message: e.message);
  //     }
  //     throw DatabaseException(message: e.message);
  //   } on SocketException {
  //     throw const NetworkException();
  //   } catch (e) {
  //     throw UnknownException(message: e.toString());
  //   }
  // }

  @override
  Future<void> deleteComment({required String commentId}) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }
      await _supabaseClient.from(Tables.comments).delete().match({
        'id': commentId,
      });
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<CommentDisplayModel> updateComment({
    required String commentId,
    required String newContent,
  }) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      // // 1. comments table의 content update
      // await _supabaseClient
      //     .from(Tables.comments)
      //     .update({'content': newContent})
      //     .match({'id': commentId});

      // // 2. comment_display_view에서 업데이트 된 댓글의 최신 정보를 조회하여 반환
      // final updatedCommentMap = await _supabaseClient
      //     .from(Views.commentDisplayView)
      //     .select()
      //     .eq('id', commentId)
      //     .single();
      final updatedCommentMap = await _supabaseClient
          .rpc(
            DBFunctions.updateCommentAndReturnCommentDisplayView,
            params: {'p_comment_id': commentId, 'p_new_content': newContent},
          )
          .single();

      return CommentDisplayModel.fromJson(updatedCommentMap);
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      if (e.code == 'PGRST116') {
        throw NotFoundException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<void> deletePost({required String postId}) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      await _supabaseClient.from(Tables.posts).delete().match({'id': postId});
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<void> deletePostFolder({required String postId}) async {
    try {
      final userId = _supabaseClient.auth.currentUser?.id;
      // print('SupbasePostRemoteDataSource: (postId: $postId) (userId: $userId)');
      if (userId == null) {
        throw const AuthenticationException(
          message: 'User not authenticated for image deletion.',
        );
      }
      final folderPath = 'public/$userId/$postId';

      // 1. 폴더 안의 모든 파일 목록을 가져옴
      final fileList = await _supabaseClient.storage
          .from(Storage.postImages)
          .list(path: folderPath);
      if (fileList.isEmpty) {
        print('fileList is empty');
        return;
      }

      // 2. 파일 경로들의 리스트를 만듦
      final filesToRemove = fileList
          .map((file) => '$folderPath/${file.name}')
          .toList();

      // print('filesToRemove: $filesToRemove');

      // 3. 파일들을 한번에 삭제
      await _supabaseClient.storage
          .from(Storage.postImages)
          .remove(filesToRemove);
    } on AuthenticationException {
      rethrow;
    } on StorageException catch (e) {
      throw StorageServerException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<PostDisplayModel> updatePost({
    required String postId,
    required String title,
    required String content,
    String? imageUrl,
  }) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }
      // // 1. 'posts' 테이블의 데이터를 업데이트합니다.
      // await _supabaseClient
      //     .from(Tables.posts)
      //     .update({'title': title, 'content': content, 'image_url': imageUrl})
      //     .match({'id': postId});

      // // 2. 업데이트 된 최신 데이터를 'post_display_view'에서 조회하여 반환
      // final updatedData = await _supabaseClient
      //     .from(Views.postDisplayView)
      //     .select()
      //     .eq('post_id', postId)
      //     .single();

      final result = await _supabaseClient
          .rpc(
            DBFunctions.updatePostAndReturnPostDisplayView,
            params: {
              'p_post_id': postId,
              'p_title': title,
              'p_content': content,
              'p_image_url': imageUrl,
            },
          )
          .single();

      return PostDisplayModel.fromJson(result);
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      if (e.code == 'PGRST116') {
        throw NotFoundException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<List<PostDisplayModel>> getMyPosts({
    required String userId,
    required int offset,
    required int limit,
  }) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      final result = await _supabaseClient.rpc(
        DBFunctions.getMyPosts,
        params: {'p_author_id': userId, 'p_offset': offset, 'p_limit': limit},
      );
      final postMaps = List<Map<String, dynamic>>.from(result as List);
      return postMaps.map((map) => PostDisplayModel.fromJson(map)).toList();
    } on AuthenticationException {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw PermissionException(message: e.message);
      }
      throw DatabaseException(message: e.message);
    } on SocketException {
      throw const NetworkException();
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }
}
