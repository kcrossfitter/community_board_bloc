import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/profile_model.dart';
import 'profile_remote_datasource.dart';

@LazySingleton(as: ProfileRemoteDataSource)
class SupabaseProfileRemoteDataSource implements ProfileRemoteDataSource {
  SupabaseProfileRemoteDataSource({required SupabaseClient supabaseClient})
    : _supabaseClient = supabaseClient;

  final SupabaseClient _supabaseClient;

  @override
  Future<ProfileModel> getProfile(String userId) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      final profileMap = await _supabaseClient
          .from(Tables.profiles)
          .select()
          .eq('id', userId)
          .single();
      return ProfileModel.fromJson(profileMap);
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
  Future<String> uploadAvatar({
    required File image,
    required String userId,
  }) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      final imageExtension = image.path.split('.').last.toLowerCase();
      final imageFileName = '${const Uuid().v4()}.$imageExtension';

      final imagePath = 'public/$userId/avatar/$imageFileName';
      // 'https://byacuxexahsfeitslgsc.supabase.co/storage/v1/object/public/post-images/public/8e00164b-3262-479c-bd94-2c3f9d079c84/06368066-9a47-4f82-a7c8-fff158a1cb8d/ba9d13ac-59b0-4938-b329-2ff7a8eeaf29.jpg'

      await _supabaseClient.storage
          .from(Storage.avatars)
          .upload(imagePath, image);
      // print('upload success');
      return _supabaseClient.storage
          .from(Storage.avatars)
          .getPublicUrl(imagePath);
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
  Future<ProfileModel> updateProfile({
    required String username,
    String? avatarUrl,
  }) async {
    try {
      // print('username: $username, avatarUrl: $avatarUrl');
      // final updatedProfileMap = await _supabaseClient
      //     .from(Tables.profiles)
      //     .update({'username': username, 'avatar_url': avatarUrl})
      //     .eq('id', userId)
      //     .select()
      //     .single();
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      final updatedProfileMap = await _supabaseClient
          .rpc(
            DBFunctions.updateUserProfile,
            params: {'new_username': username, 'new_avatar_url': avatarUrl},
          )
          .single(); // RPC가 SETOF를 반환하므로, single()로 하나의 결과만 가져옵니다.

      return ProfileModel.fromJson(updatedProfileMap);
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
  Future<void> deleteAvatar(String avatarUrl) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }
      final Uri uri = Uri.parse(avatarUrl);

      // bucket-id/public 이후
      final path = uri.pathSegments.sublist(3).join('/');
      // [public, post-images, public, 8e00164b-3262-479c-bd94-2c3f9d079c84, 06368066-9a47-4f82-a7c8-fff158a1cb8d, ba9d13ac-59b0-4938-b329-2ff7a8eeaf29.jpg]
      await _supabaseClient.storage.from(Storage.avatars).remove([path]);
    } catch (e) {
      print('Failed to delete avatar from storage: $e');
      rethrow;
    }
  }
}
