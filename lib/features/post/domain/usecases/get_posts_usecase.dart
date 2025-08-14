import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_display.dart';
import '../repositories/post_repository.dart';

class GetPostsParams extends Equatable {
  const GetPostsParams({required this.offset, this.limit = 5});

  final int offset;
  final int limit;

  @override
  List<Object> get props => [offset, limit];
}

@injectable
class GetPostsUseCase implements UseCase<List<PostDisplay>, GetPostsParams> {
  GetPostsUseCase({required PostRepository postRepository})
    : _postRepository = postRepository;

  final PostRepository _postRepository;

  @override
  Future<Either<Failure, List<PostDisplay>>> call(GetPostsParams params) async {
    return await _postRepository.getPosts(
      offset: params.offset,
      limit: params.limit,
    );
  }
}
