import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/post_repository.dart';

@injectable
class DeletePostUseCase implements UseCase<void, String> {
  DeletePostUseCase({required PostRepository postRepository})
    : _postRepository = postRepository;

  final PostRepository _postRepository;

  @override
  Future<Either<Failure, void>> call(String params) async {
    return await _postRepository.deletePost(postId: params);
  }
}
