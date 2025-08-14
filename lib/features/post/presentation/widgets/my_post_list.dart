import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// import '../../../../core/config/router/route_constants.dart';
import '../../../../core/utils/sealed_class_state.dart';
import '../blocs/my_post_list/my_post_list_bloc.dart';
import 'post_card.dart';

class MyPostList extends StatelessWidget {
  const MyPostList({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyPostListBloc, MyPostListState>(
      builder: (context, state) {
        return switch (state) {
          MyPostListInitial() || MyPostListLoadInProgress(prevData: null) =>
            const Center(child: CircularProgressIndicator()),
          MyPostListLoadFailure(failure: final f, prevData: null) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text('Error: ${f.message}', textAlign: TextAlign.center),
            ),
          ),
          _ => _buildList(context, state),
        };
      },
    );
  }

  Widget _buildList(BuildContext context, MyPostListState state) {
    final posts = state.currentOrPreviousData?.posts ?? [];
    final hasReachedMax = state.currentOrPreviousData?.hasReachedMax ?? true;

    if (posts.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text('No posts yet!'),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: hasReachedMax ? posts.length : posts.length + 1,
      itemBuilder: (context, index) {
        if (index >= posts.length) {
          return (state is MyPostListLoadInProgress && !hasReachedMax)
              ? const Center(child: CircularProgressIndicator())
              : const SizedBox.shrink();
        }

        return PostCard(post: posts[index]);
      },
    );
  }
}
