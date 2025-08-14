import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../../../../core/domain/bus/post_event_bus.dart';
import '../../../../../core/domain/bus/profile_event_bus.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/sealed_class_state.dart';
import '../../../../post/domain/entities/post_display.dart';
import '../../../../profile/domain/entities/profile.dart';
import '../../../domain/usecases/search_posts_usecase.dart';
import '../../../domain/usecases/search_users_usecase.dart';

part 'search_event.dart';
part 'search_state.dart';

EventTransformer<E> debounce<E>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}

@injectable
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({
    required SearchUsersUseCase searchUsersUseCase,
    required SearchPostsUseCase searchPostsUseCase,
    required ProfileEventBus profileEventBus,
    required PostEventBus postEventBus,
  }) : _searchUsersUsecase = searchUsersUseCase,
       _searchPostsUseCase = searchPostsUseCase,
       _profileEventBus = profileEventBus,
       _postEventBus = postEventBus,
       super(const SearchInitial()) {
    on<SearchQueryChanged>(_onSearchQueryChanged);
    on<SearchTabChanged>(_onSearchTabChanged);
    on<_SearchExecutionTriggered>(
      _onSearchExecutionTriggered,
      transformer: debounce(const Duration(milliseconds: 500)),
    );
    on<_ProfileBusEventReceived>(_onProfileBusEventReceived);
    on<_PostBusEventReceived>(_onPostBusEventReceived);

    _profileEventSubscription = _profileEventBus.stream.listen((event) {
      add(_ProfileBusEventReceived(event: event));
    });

    _postEventSubscription = _postEventBus.stream.listen((event) {
      add(_PostBusEventReceived(event: event));
    });
  }

  final SearchUsersUseCase _searchUsersUsecase;
  final SearchPostsUseCase _searchPostsUseCase;
  final ProfileEventBus _profileEventBus;
  final PostEventBus _postEventBus;

  StreamSubscription<ProfileBusEvent>? _profileEventSubscription;
  StreamSubscription<PostBusEvent>? _postEventSubscription;

  void _onSearchQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) {
    final currentModel =
        state.currentOrPreviousData ?? const SearchStateModel();
    emit(SearchLoadSuccess(data: currentModel.copyWith(query: event.query)));
    add(_SearchExecutionTriggered(query: event.query));
  }

  void _onSearchTabChanged(SearchTabChanged event, Emitter<SearchState> emit) {
    final currentModel =
        state.currentOrPreviousData ?? const SearchStateModel();
    emit(
      SearchLoadSuccess(
        data: currentModel.copyWith(currentTabIndex: event.tabIndex),
      ),
    );
    if (currentModel.query.trim().isNotEmpty) {
      add(_SearchExecutionTriggered(query: currentModel.query));
    }
  }

  void _onSearchExecutionTriggered(
    _SearchExecutionTriggered event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();
    final prevModel = state.currentOrPreviousData ?? const SearchStateModel();

    if (query.isEmpty) {
      emit(
        SearchLoadSuccess(
          data: prevModel.copyWith(users: [], posts: []),
        ),
      );
    }

    final currentTabIndex = prevModel.currentTabIndex;

    // 로딩 상태 emit
    if (currentTabIndex == 0) {
      emit(
        SearchLoadInProgress(prevData: prevModel.copyWith(isUserLoading: true)),
      );
    } else {
      emit(
        SearchLoadInProgress(prevData: prevModel.copyWith(isPostLoading: true)),
      );
    }

    // 실제 검색 실행
    if (currentTabIndex == 0) {
      final result = await _searchUsersUsecase(query);
      result.fold(
        (failure) {
          emit(
            SearchLoadFailure(
              failure: failure,
              prevData: prevModel.copyWith(isUserLoading: false),
            ),
          );
        },
        (users) {
          emit(
            SearchLoadSuccess(
              data: prevModel.copyWith(users: users, isUserLoading: false),
            ),
          );
        },
      );
    } else {
      if (query.length < 2) {
        emit(
          SearchLoadSuccess(
            data: prevModel.copyWith(posts: [], isPostLoading: false),
          ),
        );
        return;
      }
      final result = await _searchPostsUseCase(query);
      result.fold(
        (failure) {
          emit(
            SearchLoadFailure(
              failure: failure,
              prevData: prevModel.copyWith(isPostLoading: false),
            ),
          );
        },
        (posts) {
          emit(
            SearchLoadSuccess(
              data: prevModel.copyWith(posts: posts, isPostLoading: false),
            ),
          );
        },
      );
    }
  }

  void _onProfileBusEventReceived(
    _ProfileBusEventReceived event,
    Emitter<SearchState> emit,
  ) {
    final model = state.currentOrPreviousData;
    if (model == null) return;

    switch (event.event) {
      case ProfileUpdatedDispatched(profile: final updatedProfile):
        // 1. 기존 users 리스트 업데이트
        final newUsers = model.users.map((user) {
          return user.id == updatedProfile.id ? updatedProfile : user;
        }).toList();

        // 2. posts 리스트도 함께 업데이트
        final newPosts = model.posts.map((post) {
          if (post.authorId == updatedProfile.id) {
            return post.copyWith(
              authorUsername: updatedProfile.username,
              authorAvatarUrl: () => updatedProfile.avatarUrl,
            );
          }
          return post;
        }).toList();

        emit(
          SearchLoadSuccess(
            data: model.copyWith(users: newUsers, posts: newPosts),
          ),
        );
    }
  }

  void _onPostBusEventReceived(
    _PostBusEventReceived event,
    Emitter<SearchState> emit,
  ) {
    final model = state.currentOrPreviousData;
    if (model == null || model.posts.isEmpty) return;

    final updatedPosts = switch (event.event) {
      PostUpdatedDispatched(post: final updatedPost) => model.posts.map((p) {
        return p.postId == updatedPost.postId ? updatedPost : p;
      }).toList(),
      PostDeletedDispatched(postId: final deletedPostId) =>
        model.posts.where((p) => p.postId != deletedPostId).toList(),
      _ => model.posts,
    };

    emit(SearchLoadSuccess(data: model.copyWith(posts: updatedPosts)));
  }

  @override
  Future<void> close() {
    _profileEventSubscription?.cancel();
    _postEventSubscription?.cancel();
    return super.close();
  }
}
