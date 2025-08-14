import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/sealed_class_state.dart';
import '../../../../core/utils/ui_utils.dart';
import '../blocs/post_list/post_list_bloc.dart';
import '../widgets/post_card.dart';

class PostPage extends StatelessWidget {
  const PostPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PostView();
  }

  // @override
  // Widget build(BuildContext context) {
  //   return BlocProvider(
  //     create: (context) => getIt<PostListBloc>()..add(PostListFetched()),
  //     child: const PostView(),
  //   );
  // }
}

class PostView extends StatefulWidget {
  const PostView({super.key});

  @override
  State<PostView> createState() => _PostViewState();
}

class _PostViewState extends State<PostView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // context.read<PostListBloc>().add(PostListFetched());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<PostListBloc>().add(PostListNextPageFetched());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post')),
      body: BlocConsumer<PostListBloc, PostListState>(
        listenWhen: (previous, current) {
          final isPaginationFailure =
              previous is! PostListLoadFailure &&
              current is PostListLoadFailure &&
              current.prevData != null;

          final prevTransientFailure =
              previous.currentOrPreviousData?.transientFailure;
          final currentTransientFailure =
              current.currentOrPreviousData?.transientFailure;
          final isTransientFailure =
              prevTransientFailure == null && currentTransientFailure != null;

          final prevScrollEventId =
              previous.currentOrPreviousData?.scrollToTopEventId;
          final currentScrollEventId =
              current.currentOrPreviousData?.scrollToTopEventId;
          final isScrollToTopEvent = prevScrollEventId != currentScrollEventId;

          return isPaginationFailure ||
              isTransientFailure ||
              isScrollToTopEvent;
        },
        listener: (context, state) {
          final model = state.currentOrPreviousData;
          print('model.scrollToTopEventId: ${model?.scrollToTopEventId}');

          if (model?.scrollToTopEventId != null) {
            // listenWhen에서 prev/current를 비교했으므로, 여기서는 바로 실행
            _scrollController.animateTo(
              0.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
            context.read<PostListBloc>().add(PostListScrollEventConsumed());
          } else if (state is PostListLoadFailure) {
            print('state is PostListLoadFailure');

            // PostListLoadFailure 상태는 이전 데이터를 가질 수 있으므로,
            // prevData가 있는 경우에만 스낵바를 보여주는 것이 좋습니다.
            // (초기 로딩 실패는 builder에서 전체 화면 에러로 처리)
            showErrorSnackbar(context, message: state.failure.message);
          } else if (model?.transientFailure != null) {
            print('state is transientFailure');
            showErrorSnackbar(
              context,
              message: model!.transientFailure!.message,
            );
          }
        },
        builder: (context, state) {
          // 로딩 중이면서 기존 데이터가 없을 때 (초기 로딩)
          if (state is PostListLoadInProgress && state.prevData == null) {
            return const Center(child: CircularProgressIndicator());
          }
          // 초기 로드 실패
          if (state is PostListLoadFailure && state.prevData == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'Error: ${state.failure.message}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          // 데이터가 성공적을 로드되었거나, 로딩 실패 시에도 이전 데이터가 있는 경우
          final posts = state.currentOrPreviousData?.posts ?? [];
          final hasReachedMax =
              state.currentOrPreviousData?.hasReachedMax ?? true;

          if (posts.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  'There are no posts yet.\nLog in with an admin account to create your first post!',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<PostListBloc>().add(PostListRefreshed());
            },
            child: ListView.builder(
              controller: _scrollController,
              itemCount: hasReachedMax ? posts.length : posts.length + 1,
              itemBuilder: (context, index) {
                if (index >= posts.length) {
                  // 마지막 페이지가 아니고 로딩 중일 때만 인디케이터 표시
                  return (state is PostListLoadInProgress && !hasReachedMax)
                      ? const Center(child: CircularProgressIndicator())
                      : const SizedBox.shrink();
                }
                final post = posts[index];
                return PostCard(post: post);
              },
            ),
          );
        },
      ),
    );
  }
}
