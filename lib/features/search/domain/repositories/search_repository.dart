import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../post/domain/entities/post_display.dart';
import '../../../profile/domain/entities/profile.dart';

abstract interface class SearchRepository {
  Future<Either<Failure, List<PostDisplay>>> searchPosts({
    required String query,
  });

  Future<Either<Failure, List<Profile>>> searchUsers({required String query});
}
