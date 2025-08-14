import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/like_result.dart';
import '../repositories/post_repository.dart';

@injectable
class ToggleLikeUseCase implements UseCase<LikeResult, String> {
  ToggleLikeUseCase({required PostRepository postRepository})
    : _postRepository = postRepository;

  final PostRepository _postRepository;

  @override
  Future<Either<Failure, LikeResult>> call(String params) async {
    return await _postRepository.toggleLike(postId: params);
  }
}
