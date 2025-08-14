import '../../../post/data/models/post_display_model.dart';
import '../../../profile/data/models/profile_model.dart';

abstract interface class SearchRemoteDataSource {
  Future<List<PostDisplayModel>> searchPosts({required String query});
  Future<List<ProfileModel>> searchUsers({required String query});
}
