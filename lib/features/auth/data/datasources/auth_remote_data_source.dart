import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AuthRemoteDataSource {
  Future<User> signup({
    required String email,
    required String password,
    required String username,
  });

  Future<User> login({required String email, required String password});

  Future<void> logout();
}
