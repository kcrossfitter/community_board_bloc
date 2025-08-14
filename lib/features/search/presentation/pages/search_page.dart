import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/router/route_constants.dart';
import '../../../../core/di/di.dart';
import '../../../../core/utils/sealed_class_state.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../post/presentation/widgets/post_card.dart';
import '../blocs/search/search_bloc.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<SearchBloc>(),
      child: const SearchView(),
    );
  }
}

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        context.read<SearchBloc>().add(
          SearchTabChanged(tabIndex: _tabController.index),
        );
      }
    });

    _searchController.addListener(() {
      context.read<SearchBloc>().add(
        SearchQueryChanged(query: _searchController.text),
      );
      // suffix icon 즉시 update
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SearchBloc, SearchState>(
      listener: (context, state) {
        if (state is SearchLoadFailure) {
          showErrorSnackbar(context, message: state.failure.message);
        }
      },
      builder: (context, state) {
        final model = state.currentOrPreviousData ?? const SearchStateModel();
        final isLoading =
            (_tabController.index == 0 && model.isUserLoading) ||
            (_tabController.index == 1 && model.isPostLoading);

        return Scaffold(
          appBar: AppBar(
            title: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search users or posts...',
                border: InputBorder.none,
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: _searchController.clear,
                        icon: const Icon(Icons.clear, size: 20),
                      )
                    : null,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(kTextTabBarHeight + 3),
              child: Column(
                children: [
                  TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(text: 'Users'),
                      Tab(text: 'Posts'),
                    ],
                  ),
                  SizedBox(
                    height: 3,
                    child: isLoading ? const LinearProgressIndicator() : null,
                  ),
                ],
              ),
            ),
          ),

          body: TabBarView(
            controller: _tabController,
            children: [
              _buildUserResultsTab(context, state),
              _buildPostResultsTab(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUserResultsTab(BuildContext context, SearchState state) {
    final model = state.currentOrPreviousData;
    if (model == null) {
      return const Center(child: Text('Enter a query to search'));
    }

    if (model.isUserLoading && model.users.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (model.query.trim().isEmpty) {
      return const Center(child: Text('Search for users by their username.'));
    }

    if (model.users.isEmpty && !model.isUserLoading) {
      return Center(child: Text('No users found for "${model.query}"'));
    }

    return ListView.builder(
      itemCount: model.users.length,
      itemBuilder: (context, index) {
        final user = model.users[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage:
                (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                ? CachedNetworkImageProvider(user.avatarUrl!)
                : null,
            child: (user.avatarUrl == null || user.avatarUrl!.isEmpty)
                ? const Icon(Icons.person)
                : null,
          ),
          title: Text(user.username),
          onTap: () {
            context.pushNamed(
              RouteNames.userDetail,
              pathParameters: {'userId': user.id},
            );
          },
        );
      },
    );
  }

  Widget _buildPostResultsTab(BuildContext context, SearchState state) {
    final model = state.currentOrPreviousData;
    if (model == null) {
      return const Center(child: Text('Enter a query to search.'));
    }

    final query = model.query.trim();

    if (model.isPostLoading && model.posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (query.isEmpty || query.length < 2) {
      return const Center(
        child: Text('Enter at least 2 characters to search for posts.'),
      );
    }

    if (model.posts.isEmpty && !model.isPostLoading) {
      return Center(child: Text('No posts found for "${model.query}".'));
    }

    return ListView.builder(
      itemCount: model.posts.length,
      itemBuilder: (context, index) {
        return PostCard(
          post: model.posts[index],
          // detailRouteName: RouteNames.searchPostDetail,
        );
      },
    );
  }
}
