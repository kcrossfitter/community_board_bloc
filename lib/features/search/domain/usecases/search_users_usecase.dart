import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/profile.dart';
import '../repositories/search_repository.dart';

@injectable
class SearchUsersUseCase implements UseCase<List<Profile>, String> {
  SearchUsersUseCase({required SearchRepository searchRepository})
    : _searchRepository = searchRepository;

  final SearchRepository _searchRepository;

  @override
  Future<Either<Failure, List<Profile>>> call(String params) async {
    return await _searchRepository.searchUsers(query: params);
  }
}
