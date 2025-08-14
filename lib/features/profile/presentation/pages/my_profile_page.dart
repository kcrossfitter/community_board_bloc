import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/router/route_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/di.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/sealed_class_state.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../auth/presentation/blocs/authentication/authentication_bloc.dart';
import '../../../post/presentation/blocs/my_post_list/my_post_list_bloc.dart';
import '../../../post/presentation/widgets/my_post_list.dart';
import '../../domain/entities/profile.dart';
import '../blocs/profile/profile_bloc.dart';

class MyProfilePage extends StatelessWidget {
  const MyProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.select(
      (AuthenticationBloc bloc) => bloc.state.user?.id,
    );

    if (userId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<ProfileBloc>()..add(MyProfileFetched()),
        ),
        BlocProvider(
          create: (context) =>
              getIt<MyPostListBloc>()..add(MyPostListFetched(userId: userId)),
        ),
      ],
      child: const MyProfileView(),
    );
  }
}

class MyProfileView extends StatelessWidget {
  const MyProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<MyPostListBloc, MyPostListState>(
      listenWhen: (previous, current) {
        // pagination/새로 고침 실패 감지 (초기 로드 실패는 제외)
        final isPaginationFailure =
            previous is! MyPostListLoadFailure &&
            current is MyPostListLoadFailure &&
            current.prevData != null;

        // 좋아요 토글 등 일시적 실패 감지
        final prevTransientFailure =
            previous.currentOrPreviousData?.transientFailure;
        final currentTransientFailure =
            current.currentOrPreviousData?.transientFailure;
        final isTransientFailure =
            prevTransientFailure == null && currentTransientFailure != null;

        return isPaginationFailure || isTransientFailure;
      },
      listener: (context, state) {
        Failure? failure;
        if (state is MyPostListLoadFailure) {
          failure = state.failure;
        } else if (state.currentOrPreviousData?.transientFailure != null) {
          failure = state.currentOrPreviousData!.transientFailure;
        }
        if (failure != null) {
          showErrorSnackbar(context, message: failure.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Profile'),
          actions: [
            IconButton(
              onPressed: () {
                context.pushNamed(
                  RouteNames.profileEdit,
                  extra: context.read<ProfileBloc>(),
                );
              },
              icon: const Icon(Icons.edit),
            ),
            IconButton(
              onPressed: () {
                context.read<AuthenticationBloc>().add(
                  AuthenticationLogoutRequested(),
                );
              },
              tooltip: 'Logout',
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            // switch문은 모든 케이스를 커버해야 하므로, 마지막에 와일드카드 패턴 `_`를 사용합니다.
            return switch (state) {
              // 1. 초기 로딩 상태: 데이터가 아예 없으므로 로딩 인디케이터 표시
              ProfileInitial() || ProfileLoadInProgress(prevData: null) =>
                const Center(child: CircularProgressIndicator()),

              // 2. 초기 로드 실패 상태: 보여줄 이전 데이터도 없으므로 에러 메시지 표시
              ProfileLoadFailure(:final failure, prevData: null) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Error: ${failure.message}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

              // 3. 그 외 모든 경우:
              //    - ProfileLoadSuccess
              //    - ProfileLoadInProgress (새로고침 중)
              //    - ProfileLoadFailure (새로고침 실패)
              //    이 모든 경우는 보여줄 이전 데이터(prevData)가 있으므로, _ProfileContent를 표시합니다.
              //    새로고침 실패 에러는 이미 BlocListener가 스낵바로 처리해주고 있습니다.
              _ => _ProfileContent(profile: state.currentOrPreviousData!),
            };
          },
        ),
        floatingActionButton: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoadSuccess && state.data.role == Roles.admin) {
              return FloatingActionButton(
                heroTag: null,
                onPressed: () {
                  context.push(RoutePaths.postCreate);
                },
                tooltip: 'Create Post',
                child: const Icon(Icons.add),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<ProfileBloc>().add(MyProfileFetched());
        if (profile.role == Roles.admin) {
          context.read<MyPostListBloc>().add(
            MyPostListFetched(userId: profile.id),
          );
        }
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels >=
              notification.metrics.maxScrollExtent - 200) {
            if (profile.role == Roles.admin) {
              context.read<MyPostListBloc>().add(
                MyPostListNextPageFetched(userId: profile.id),
              );
            }
          }
          return false;
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 60,
                  child: profile.avatarUrl == null
                      ? const Icon(Icons.person, size: 60)
                      : ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: profile.avatarUrl!,
                            placeholder: (context, url) =>
                                const CircularProgressIndicator(),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error_outline),
                            fit: BoxFit.cover,
                            width: 120,
                            height: 120,
                          ),
                        ),
                ),
                const SizedBox(height: 24),
                Text(
                  profile.username,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Role: ${profile.role}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (profile.role == Roles.admin) ...[
                  const SizedBox(height: 32),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'My Posts',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  MyPostList(userId: profile.id),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
