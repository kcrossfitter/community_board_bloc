import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../post/domain/entities/post_display.dart';
import '../repositories/search_repository.dart';

@injectable
class SearchPostsUseCase implements UseCase<List<PostDisplay>, String> {
  SearchPostsUseCase({required SearchRepository searchRepository})
    : _searchRepository = searchRepository;

  final SearchRepository _searchRepository;

  @override
  Future<Either<Failure, List<PostDisplay>>> call(String params) async {
    return await _searchRepository.searchPosts(query: params);
  }
}
