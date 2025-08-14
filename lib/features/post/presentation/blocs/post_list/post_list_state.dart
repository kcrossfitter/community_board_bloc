part of 'post_list_bloc.dart';

typedef PostListState = SealedClassState<Failure, PostListStateModel>;

typedef PostListInitial = SealedClassInitial<Failure, PostListStateModel>;
typedef PostListLoadInProgress =
    SealedClassLoadInProgress<Failure, PostListStateModel>;
typedef PostListLoadSuccess =
    SealedClassLoadSuccess<Failure, PostListStateModel>;
typedef PostListLoadFailure =
    SealedClassLoadFailure<Failure, PostListStateModel>;

class PostListStateModel extends Equatable {
  const PostListStateModel({
    this.posts = const [],
    this.hasReachedMax = false,
    this.transientFailure,
    this.scrollToTopEventId,
  });

  final List<PostDisplay> posts;
  final bool hasReachedMax;
  final Failure? transientFailure;
  final int? scrollToTopEventId;

  @override
  List<Object?> get props => [
    posts,
    hasReachedMax,
    transientFailure,
    scrollToTopEventId,
  ];

  PostListStateModel copyWith({
    List<PostDisplay>? posts,
    bool? hasReachedMax,
    Failure? Function()? transientFailure,
    int? Function()? scrollToTopEventId,
  }) {
    return PostListStateModel(
      posts: posts ?? this.posts,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      transientFailure: transientFailure != null
          ? transientFailure()
          : this.transientFailure,
      scrollToTopEventId: scrollToTopEventId != null
          ? scrollToTopEventId()
          : this.scrollToTopEventId,
    );
  }
}
