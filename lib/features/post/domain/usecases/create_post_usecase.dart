import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_display.dart';
import '../repositories/post_repository.dart';

class CreatePostParams extends Equatable {
  const CreatePostParams({
    required this.postId,
    required this.title,
    required this.content,
    this.imageUrl,
  });

  final String postId;
  final String title;
  final String content;
  final String? imageUrl;

  @override
  List<Object?> get props => [postId, title, content, imageUrl];
}

@injectable
class CreatePostUseCase implements UseCase<PostDisplay, CreatePostParams> {
  CreatePostUseCase({required PostRepository postRepository})
    : _postRepository = postRepository;

  final PostRepository _postRepository;

  @override
  Future<Either<Failure, PostDisplay>> call(CreatePostParams params) async {
    return await _postRepository.createPost(
      postId: params.postId,
      title: params.title,
      content: params.content,
      imageUrl: params.imageUrl,
    );
  }
}
// @injectable
// class CreatePostUseCase implements UseCase<void, CreatePostParams> {
//   CreatePostUseCase({required PostRepository postRepository})
//     : _postRepository = postRepository;

//   final PostRepository _postRepository;

//   @override
//   Future<Either<Failure, void>> call(CreatePostParams params) async {
//     return await _postRepository.createPost(
//       postId: params.postId,
//       title: params.title,
//       content: params.content,
//       imageUrl: params.imageUrl,
//     );
//   }
// }
