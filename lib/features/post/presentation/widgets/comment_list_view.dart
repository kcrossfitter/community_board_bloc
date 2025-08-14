import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/sealed_class_state.dart';
import '../blocs/comment_list/comment_list_bloc.dart';
import 'comment_card.dart';

class CommentListView extends StatelessWidget {
  const CommentListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CommentListBloc, CommentListState>(
      builder: (context, state) {
        return switch (state) {
          CommentListInitial() || CommentListLoadInProgress(prevData: null) =>
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
          CommentListLoadFailure(failure: final f, prevData: null) =>
            SliverFillRemaining(
              child: Center(child: Text('Error: ${f.message}')),
            ),
          _ => _buildCommentSliverList(context, state),
        };
      },
    );
  }

  Widget _buildCommentSliverList(BuildContext context, CommentListState state) {
    final comments = state.currentOrPreviousData?.comments ?? [];
    final hasReachedMax = state.currentOrPreviousData?.hasReachedMax ?? true;

    if (comments.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: Text('No comments yet')),
        ),
      );
    }

    return SliverList.builder(
      itemCount: hasReachedMax ? comments.length : comments.length + 1,
      itemBuilder: (context, index) {
        if (index >= comments.length) {
          return (state is CommentListLoadInProgress)
              ? const Center(child: CircularProgressIndicator())
              : const SizedBox.shrink();
        }
        return CommentCard(comment: comments[index]);
      },
    );
  }
}
