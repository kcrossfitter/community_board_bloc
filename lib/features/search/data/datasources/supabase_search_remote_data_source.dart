import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../post/data/models/post_display_model.dart';
import '../../../profile/data/models/profile_model.dart';
import 'search_remote_data_source.dart';

@LazySingleton(as: SearchRemoteDataSource)
class SupabaseSearchRemoteDataSource implements SearchRemoteDataSource {
  SupabaseSearchRemoteDataSource({required SupabaseClient supabaseClient})
    : _supabaseClient = supabaseClient;

  final SupabaseClient _supabaseClient;

  @override
  Future<List<PostDisplayModel>> searchPosts({required String query}) async {
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      // 'search_posts' RPC 함수 호출
      final result = await _supabaseClient.rpc(
        DBFunctions.searchPosts,
        params: {'p_search_query': query},
      );

      // RPC 결과는 List<dynamic>이므로, List<Map<String,dynamic>>으로 변환 필요
      final searchMaps = List<Map<String, dynamic>>.from(result as List);
      return searchMaps.map((map) => PostDisplayModel.fromJson(map)).toList();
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
  Future<List<ProfileModel>> searchUsers({required String query}) async {
    if (query.trim().isEmpty) {
      return [];
    }
    try {
      if (_supabaseClient.auth.currentUser == null) {
        throw const AuthenticationException(
          message: 'User is not authenticated',
        );
      }

      final List<Map<String, dynamic>> response = await _supabaseClient
          .from(Tables.profiles)
          .select()
          .ilike('username', '%$query%')
          .limit(10);
      return response.map((map) => ProfileModel.fromJson(map)).toList();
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
