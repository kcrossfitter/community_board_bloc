// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:go_router/go_router.dart' as _i583;
import 'package:injectable/injectable.dart' as _i526;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;

import '../../features/auth/data/datasources/auth_remote_data_source.dart'
    as _i107;
import '../../features/auth/data/datasources/supabase_auth_remote_data_source.dart'
    as _i34;
import '../../features/auth/data/repositories/auth_repository_impl.dart'
    as _i153;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i787;
import '../../features/auth/domain/usecases/login_usecase.dart' as _i188;
import '../../features/auth/domain/usecases/logout_usecase.dart' as _i48;
import '../../features/auth/domain/usecases/signup_usecase.dart' as _i57;
import '../../features/auth/presentation/blocs/authentication/authentication_bloc.dart'
    as _i652;
import '../../features/auth/presentation/blocs/login/login_bloc.dart' as _i1018;
import '../../features/auth/presentation/blocs/signup/signup_bloc.dart' as _i41;
import '../../features/post/data/datasources/post_remote_data_source.dart'
    as _i297;
import '../../features/post/data/datasources/supabase_post_remote_data_source.dart'
    as _i997;
import '../../features/post/data/repositories/post_repository_impl.dart'
    as _i1039;
import '../../features/post/domain/repositories/post_repository.dart' as _i786;
import '../../features/post/domain/usecases/create_comment_usecase.dart'
    as _i363;
import '../../features/post/domain/usecases/create_post_usecase.dart' as _i834;
import '../../features/post/domain/usecases/delete_comment_usecase.dart'
    as _i277;
import '../../features/post/domain/usecases/delete_post_folder_usecase.dart'
    as _i388;
import '../../features/post/domain/usecases/delete_post_usecase.dart' as _i64;
import '../../features/post/domain/usecases/get_comments_usecase.dart' as _i886;
import '../../features/post/domain/usecases/get_my_posts_usecase.dart'
    as _i1012;
import '../../features/post/domain/usecases/get_post_detail_usecase.dart'
    as _i794;
import '../../features/post/domain/usecases/get_posts_usecase.dart' as _i275;
import '../../features/post/domain/usecases/toggle_like_usecase.dart' as _i24;
import '../../features/post/domain/usecases/update_comment_usecase.dart'
    as _i76;
import '../../features/post/domain/usecases/update_post_usecase.dart' as _i1063;
import '../../features/post/domain/usecases/upload_post_image_usecase.dart'
    as _i67;
import '../../features/post/presentation/blocs/comment_list/comment_list_bloc.dart'
    as _i1009;
import '../../features/post/presentation/blocs/my_post_list/my_post_list_bloc.dart'
    as _i146;
import '../../features/post/presentation/blocs/post_detail/post_detail_bloc.dart'
    as _i169;
import '../../features/post/presentation/blocs/post_form/post_form_bloc.dart'
    as _i79;
import '../../features/post/presentation/blocs/post_list/post_list_bloc.dart'
    as _i409;
import '../../features/profile/data/datasources/profile_remote_datasource.dart'
    as _i327;
import '../../features/profile/data/datasources/supabase_profile_remote_data_source.dart'
    as _i185;
import '../../features/profile/data/repositories/profile_repository_impl.dart'
    as _i334;
import '../../features/profile/domain/repositories/profile_repository.dart'
    as _i894;
import '../../features/profile/domain/usecases/get_profile_usecase.dart'
    as _i965;
import '../../features/profile/domain/usecases/update_profile_usecase.dart'
    as _i478;
import '../../features/profile/presentation/blocs/edit_profile/edit_profile_bloc.dart'
    as _i1033;
import '../../features/profile/presentation/blocs/profile/profile_bloc.dart'
    as _i349;
import '../../features/profile/presentation/blocs/user_profile/user_profile_bloc.dart'
    as _i634;
import '../../features/search/data/datasources/search_remote_data_source.dart'
    as _i280;
import '../../features/search/data/datasources/supabase_search_remote_data_source.dart'
    as _i991;
import '../../features/search/data/repositories/search_repository_impl.dart'
    as _i1017;
import '../../features/search/domain/repositories/search_repository.dart'
    as _i357;
import '../../features/search/domain/usecases/search_posts_usecase.dart'
    as _i238;
import '../../features/search/domain/usecases/search_users_usecase.dart'
    as _i214;
import '../../features/search/presentation/blocs/search/search_bloc.dart'
    as _i608;
import '../blocs/realtime/realtime_bloc.dart' as _i743;
import '../domain/bus/post_event_bus.dart' as _i266;
import '../domain/bus/profile_event_bus.dart' as _i269;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.singleton<_i454.SupabaseClient>(() => registerModule.supabaseClient);
    gh.singleton<_i266.PostEventBus>(
      () => _i266.PostEventBus(),
      dispose: (i) => i.dispose(),
    );
    gh.singleton<_i269.ProfileEventBus>(
      () => _i269.ProfileEventBus(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i297.PostRemoteDataSource>(
      () => _i997.SupabasePostRemoteDataSource(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i327.ProfileRemoteDataSource>(
      () => _i185.SupabaseProfileRemoteDataSource(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i894.ProfileRepository>(
      () => _i334.ProfileRepositoryImpl(
        profileRemoteDataSource: gh<_i327.ProfileRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i107.AuthRemoteDataSource>(
      () => _i34.SupabaseAuthRemoteDataSource(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.lazySingleton<_i787.AuthRepository>(
      () => _i153.AuthRepositoryImpl(
        authRemoteDataSource: gh<_i107.AuthRemoteDataSource>(),
      ),
    );
    gh.factory<_i478.UpdateProfileUseCase>(
      () => _i478.UpdateProfileUseCase(
        profileRepository: gh<_i894.ProfileRepository>(),
      ),
    );
    gh.factory<_i965.GetProfileUseCase>(
      () => _i965.GetProfileUseCase(
        profileRepository: gh<_i894.ProfileRepository>(),
      ),
    );
    gh.lazySingleton<_i280.SearchRemoteDataSource>(
      () => _i991.SupabaseSearchRemoteDataSource(
        supabaseClient: gh<_i454.SupabaseClient>(),
      ),
    );
    gh.factory<_i634.UserProfileBloc>(
      () => _i634.UserProfileBloc(
        getProfileUseCase: gh<_i965.GetProfileUseCase>(),
      ),
    );
    gh.lazySingleton<_i357.SearchRepository>(
      () => _i1017.SearchRepositoryImpl(
        searchRemoteDataSource: gh<_i280.SearchRemoteDataSource>(),
      ),
    );
    gh.factory<_i214.SearchUsersUseCase>(
      () => _i214.SearchUsersUseCase(
        searchRepository: gh<_i357.SearchRepository>(),
      ),
    );
    gh.factory<_i238.SearchPostsUseCase>(
      () => _i238.SearchPostsUseCase(
        searchRepository: gh<_i357.SearchRepository>(),
      ),
    );
    gh.factory<_i1033.EditProfileBloc>(
      () => _i1033.EditProfileBloc(
        updateProfileUseCase: gh<_i478.UpdateProfileUseCase>(),
        profileEventBus: gh<_i269.ProfileEventBus>(),
      ),
    );
    gh.factory<_i57.SignupUseCase>(
      () => _i57.SignupUseCase(authRepository: gh<_i787.AuthRepository>()),
    );
    gh.factory<_i188.LoginUseCase>(
      () => _i188.LoginUseCase(authRepository: gh<_i787.AuthRepository>()),
    );
    gh.factory<_i48.LogoutUseCase>(
      () => _i48.LogoutUseCase(authRepository: gh<_i787.AuthRepository>()),
    );
    gh.lazySingleton<_i786.PostRepository>(
      () => _i1039.PostRepositoryImpl(
        postRemoteDataSource: gh<_i297.PostRemoteDataSource>(),
      ),
    );
    gh.factory<_i608.SearchBloc>(
      () => _i608.SearchBloc(
        searchUsersUseCase: gh<_i214.SearchUsersUseCase>(),
        searchPostsUseCase: gh<_i238.SearchPostsUseCase>(),
        profileEventBus: gh<_i269.ProfileEventBus>(),
        postEventBus: gh<_i266.PostEventBus>(),
      ),
    );
    gh.factory<_i794.GetPostDetailUseCase>(
      () => _i794.GetPostDetailUseCase(
        postRepository: gh<_i786.PostRepository>(),
      ),
    );
    gh.factory<_i24.ToggleLikeUseCase>(
      () => _i24.ToggleLikeUseCase(postRepository: gh<_i786.PostRepository>()),
    );
    gh.factory<_i67.UploadPostImageUseCase>(
      () => _i67.UploadPostImageUseCase(
        postRepository: gh<_i786.PostRepository>(),
      ),
    );
    gh.factory<_i834.CreatePostUseCase>(
      () => _i834.CreatePostUseCase(postRepository: gh<_i786.PostRepository>()),
    );
    gh.factory<_i1012.GetMyPostsUseCase>(
      () =>
          _i1012.GetMyPostsUseCase(postRepository: gh<_i786.PostRepository>()),
    );
    gh.factory<_i886.GetCommentsUseCase>(
      () =>
          _i886.GetCommentsUseCase(postRepository: gh<_i786.PostRepository>()),
    );
    gh.factory<_i277.DeleteCommentUseCase>(
      () => _i277.DeleteCommentUseCase(
        postRepository: gh<_i786.PostRepository>(),
      ),
    );
    gh.factory<_i388.DeletePostFolderUseCase>(
      () => _i388.DeletePostFolderUseCase(
        postRepository: gh<_i786.PostRepository>(),
      ),
    );
    gh.factory<_i64.DeletePostUseCase>(
      () => _i64.DeletePostUseCase(postRepository: gh<_i786.PostRepository>()),
    );
    gh.factory<_i1063.UpdatePostUseCase>(
      () =>
          _i1063.UpdatePostUseCase(postRepository: gh<_i786.PostRepository>()),
    );
    gh.factory<_i275.GetPostsUseCase>(
      () => _i275.GetPostsUseCase(postRepository: gh<_i786.PostRepository>()),
    );
    gh.factory<_i363.CreateCommentUseCase>(
      () => _i363.CreateCommentUseCase(
        postRepository: gh<_i786.PostRepository>(),
      ),
    );
    gh.factory<_i76.UpdateCommentUseCase>(
      () =>
          _i76.UpdateCommentUseCase(postRepository: gh<_i786.PostRepository>()),
    );
    gh.factory<_i169.PostDetailBloc>(
      () => _i169.PostDetailBloc(
        getPostDetailUseCase: gh<_i794.GetPostDetailUseCase>(),
        toggleLikeUseCase: gh<_i24.ToggleLikeUseCase>(),
        deletePostUseCase: gh<_i64.DeletePostUseCase>(),
        deletePostFolderUseCase: gh<_i388.DeletePostFolderUseCase>(),
        postEventBus: gh<_i266.PostEventBus>(),
      ),
    );
    gh.factory<_i743.RealtimeBloc>(
      () => _i743.RealtimeBloc(
        supabaseClient: gh<_i454.SupabaseClient>(),
        getPostDetailUseCase: gh<_i794.GetPostDetailUseCase>(),
      ),
    );
    gh.factory<_i146.MyPostListBloc>(
      () => _i146.MyPostListBloc(
        getMyPostsUseCase: gh<_i1012.GetMyPostsUseCase>(),
        postEventBus: gh<_i266.PostEventBus>(),
        profileEventBus: gh<_i269.ProfileEventBus>(),
      ),
    );
    gh.factory<_i79.PostFormBloc>(
      () => _i79.PostFormBloc(
        createPostUseCase: gh<_i834.CreatePostUseCase>(),
        updatePostUseCase: gh<_i1063.UpdatePostUseCase>(),
        uploadPostImageUseCase: gh<_i67.UploadPostImageUseCase>(),
        getPostDetailUseCase: gh<_i794.GetPostDetailUseCase>(),
        postEventBus: gh<_i266.PostEventBus>(),
      ),
    );
    gh.factory<_i41.SignupBloc>(
      () => _i41.SignupBloc(signupUseCase: gh<_i57.SignupUseCase>()),
    );
    gh.factory<_i1018.LoginBloc>(
      () => _i1018.LoginBloc(loginUseCase: gh<_i188.LoginUseCase>()),
    );
    gh.factory<_i1009.CommentListBloc>(
      () => _i1009.CommentListBloc(
        getCommentsUseCase: gh<_i886.GetCommentsUseCase>(),
        createCommentUseCase: gh<_i363.CreateCommentUseCase>(),
        deleteCommentUseCase: gh<_i277.DeleteCommentUseCase>(),
        updateCommentUseCase: gh<_i76.UpdateCommentUseCase>(),
        getPostDetailUseCase: gh<_i794.GetPostDetailUseCase>(),
        postEventBus: gh<_i266.PostEventBus>(),
      ),
    );
    gh.singleton<_i652.AuthenticationBloc>(
      () => _i652.AuthenticationBloc(
        supabaseClient: gh<_i454.SupabaseClient>(),
        logoutUseCase: gh<_i48.LogoutUseCase>(),
      ),
      dispose: (i) => i.close(),
    );
    gh.factory<_i349.ProfileBloc>(
      () => _i349.ProfileBloc(
        getProfileUseCase: gh<_i965.GetProfileUseCase>(),
        authenticationBloc: gh<_i652.AuthenticationBloc>(),
      ),
    );
    gh.factory<_i409.PostListBloc>(
      () => _i409.PostListBloc(
        getPostsUseCase: gh<_i275.GetPostsUseCase>(),
        toggleLikeUseCase: gh<_i24.ToggleLikeUseCase>(),
        postEventBus: gh<_i266.PostEventBus>(),
        profileEventBus: gh<_i269.ProfileEventBus>(),
      ),
    );
    gh.lazySingleton<_i583.GoRouter>(
      () => registerModule.router(gh<_i652.AuthenticationBloc>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
