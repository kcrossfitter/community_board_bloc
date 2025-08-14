import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/comment_display.dart';
import '../repositories/post_repository.dart';

class UpdateCommentParams extends Equatable {
  const UpdateCommentParams({
    required this.commentId,
    required this.newContent,
  });

  final String commentId;
  final String newContent;

  @override
  List<Object> get props => [commentId, newContent];
}

@injectable
class UpdateCommentUseCase
    implements UseCase<CommentDisplay, UpdateCommentParams> {
  UpdateCommentUseCase({required PostRepository postRepository})
    : _postRepository = postRepository;

  final PostRepository _postRepository;

  @override
  Future<Either<Failure, CommentDisplay>> call(
    UpdateCommentParams params,
  ) async {
    return await _postRepository.updateComment(
      commentId: params.commentId,
      newContent: params.newContent,
    );
  }
}
