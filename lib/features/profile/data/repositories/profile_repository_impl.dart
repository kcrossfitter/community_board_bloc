import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required ProfileRemoteDataSource profileRemoteDataSource,
  }) : _profileRemoteDataSource = profileRemoteDataSource;

  final ProfileRemoteDataSource _profileRemoteDataSource;

  @override
  Future<Either<Failure, Profile>> getProfile(String userId) async {
    try {
      final profile = await _profileRemoteDataSource.getProfile(userId);
      return Right(profile);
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
  Future<Either<Failure, String>> uploadAvatar({
    required File image,
    required String userId,
  }) async {
    try {
      // print('File: $image, userId: $userId');
      final url = await _profileRemoteDataSource.uploadAvatar(
        image: image,
        userId: userId,
      );
      // print('url: $url');
      return Right(url);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(message: e.message));
    } on StorageServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on UnknownException catch (e) {
      return Left(UnknownFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, Profile>> updateProfile({
    required String username,
    String? avatarUrl,
  }) async {
    try {
      final updatedProfile = await _profileRemoteDataSource.updateProfile(
        // userId: userId,
        username: username,
        avatarUrl: avatarUrl,
      );
      return Right(updatedProfile);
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
  Future<Either<Failure, void>> deleteAvatar(String avatarUrl) async {
    try {
      await _profileRemoteDataSource.deleteAvatar(avatarUrl);
      return const Right(null);
    } catch (e) {
      return const Right(null);
    }
  }
}
