import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/post_repository.dart';

class UploadPostImageParams extends Equatable {
  const UploadPostImageParams({required this.image, required this.postId});

  final File image;
  final String postId;

  @override
  List<Object> get props => [image, postId];
}

@injectable
class UploadPostImageUseCase implements UseCase<String, UploadPostImageParams> {
  UploadPostImageUseCase({required PostRepository postRepository})
    : _postRepository = postRepository;

  final PostRepository _postRepository;

  @override
  Future<Either<Failure, String>> call(UploadPostImageParams params) async {
    return await _postRepository.uploadPostImage(
      image: params.image,
      postId: params.postId,
    );
  }
}
