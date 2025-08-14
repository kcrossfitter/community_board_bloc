import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/post_repository.dart';

@injectable
class DeletePostFolderUseCase implements UseCase<void, String> {
  DeletePostFolderUseCase({required PostRepository postRepository})
    : _postRepository = postRepository;

  final PostRepository _postRepository;

  @override
  Future<Either<Failure, void>> call(String params) async {
    // print('DeletePostFolderUseCase: (postId: $params)');
    return await _postRepository.deletePostFolder(postId: params);
  }
}
