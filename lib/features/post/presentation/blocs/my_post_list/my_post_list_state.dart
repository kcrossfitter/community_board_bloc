part of 'my_post_list_bloc.dart';

typedef MyPostListState = SealedClassState<Failure, PostListStateModel>;

typedef MyPostListInitial = SealedClassInitial<Failure, PostListStateModel>;
typedef MyPostListLoadInProgress =
    SealedClassLoadInProgress<Failure, PostListStateModel>;
typedef MyPostListLoadSuccess =
    SealedClassLoadSuccess<Failure, PostListStateModel>;
typedef MyPostListLoadFailure =
    SealedClassLoadFailure<Failure, PostListStateModel>;
