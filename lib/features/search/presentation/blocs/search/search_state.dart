part of 'search_bloc.dart';

// 1. SealedClassState를 사용하도록 typedef 정의
typedef SearchState = SealedClassState<Failure, SearchStateModel>;

typedef SearchInitial = SealedClassInitial<Failure, SearchStateModel>;
typedef SearchLoadInProgress =
    SealedClassLoadInProgress<Failure, SearchStateModel>;
typedef SearchLoadSuccess = SealedClassLoadSuccess<Failure, SearchStateModel>;
typedef SearchLoadFailure = SealedClassLoadFailure<Failure, SearchStateModel>;

// 2. UI에 필요한 모든 데이터를 담을 모델 클래스
class SearchStateModel extends Equatable {
  const SearchStateModel({
    this.users = const [],
    this.posts = const [],
    this.query = '',
    this.currentTabIndex = 0,
    this.isUserLoading = false,
    this.isPostLoading = false,
  });

  final List<Profile> users;
  final List<PostDisplay> posts;
  final String query;
  final int currentTabIndex; // 0 for Users, 1 for Posts
  final bool isUserLoading;
  final bool isPostLoading;

  @override
  List<Object> get props => [
    users,
    posts,
    query,
    currentTabIndex,
    isUserLoading,
    isPostLoading,
  ];

  SearchStateModel copyWith({
    List<Profile>? users,
    List<PostDisplay>? posts,
    String? query,
    int? currentTabIndex,
    bool? isUserLoading,
    bool? isPostLoading,
  }) {
    return SearchStateModel(
      users: users ?? this.users,
      posts: posts ?? this.posts,
      query: query ?? this.query,
      currentTabIndex: currentTabIndex ?? this.currentTabIndex,
      isUserLoading: isUserLoading ?? this.isUserLoading,
      isPostLoading: isPostLoading ?? this.isPostLoading,
    );
  }
}
