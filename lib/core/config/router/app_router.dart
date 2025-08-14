import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/presentation/blocs/authentication/authentication_bloc.dart';
import '../../../features/auth/presentation/pages/login_page.dart';
import '../../../features/auth/presentation/pages/signup_page.dart';
import '../../../features/post/presentation/pages/post_form_page.dart';
import '../../../features/post/presentation/pages/post_detail_page.dart';
import '../../../features/post/presentation/pages/post_page.dart';
import '../../../features/search/presentation/pages/search_page.dart';
import '../../../features/profile/presentation/blocs/profile/profile_bloc.dart';
import '../../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../../features/profile/presentation/pages/my_profile_page.dart';
import '../../../features/profile/presentation/pages/user_profile_page.dart';
import '../../../features/splash/presentation/pages/splash_page.dart';
import '../../widgets/error_page.dart';
import '../../widgets/scaffold_with_nav_bar.dart';
import 'go_router_refresh_stream.dart';
import 'route_constants.dart';

GoRouter createRouter(AuthenticationBloc authBloc) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (BuildContext context, GoRouterState state) {
      // final wasRefreshed = ref.read(authEventFlagProvider);
      // if (wasRefreshed) {
      //   ref.read(authEventFlagProvider.notifier).clear();
      //   return null; // ✅ redirect 하지 않음
      // }
      final authStatus = authBloc.state.status;
      final String location = state.matchedLocation;

      final isSplash = location == RoutePaths.splash;
      final isAuthRoute =
          location == RoutePaths.login || location == RoutePaths.signup;

      // 1. 인증 상태가 아직 확인되지 않은 경우
      if (authStatus == AuthenticationStatus.unknown) {
        // 아직 초기값이 없거나 로딩 중
        // Splash 화면이 아니면 Splash 화면으로, Splash 화면이면 그대로 둠
        return isSplash ? null : RoutePaths.splash;
      }

      // 2. 인증된 경우
      if (authStatus == AuthenticationStatus.authenticated) {
        // Splash나 인증 관련 페이지에 있다면 메인 페이지로
        if (isSplash || isAuthRoute) return RoutePaths.post;
      }
      // 3. 인증 되지 않은 경우
      else {
        // Splash나 인증 관련 페이지가 아닌 다른 곳에 있다면 로그인 페이지로
        if (!isAuthRoute) return RoutePaths.login;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.splash, // /splash
        name: RouteNames.splash,
        builder: (BuildContext context, GoRouterState state) {
          return const SplashPage();
        },
      ),
      GoRoute(
        path: RoutePaths.login, // /login
        name: RouteNames.login,
        builder: (BuildContext context, GoRouterState state) {
          return const LoginPage();
        },
      ),
      GoRoute(
        path: RoutePaths.signup, // /signup
        name: RouteNames.signup,
        builder: (BuildContext context, GoRouterState state) {
          return const SignupPage();
        },
      ),
      GoRoute(
        path: RoutePaths.postCreate, // /create
        name: RouteNames.postCreate,
        // fullscreenDialog: true, // Modal 처럼 보이게 할 수 있음
        builder: (context, state) => const PostFormPage(),
      ),
      GoRoute(
        path: RoutePaths.userDetail, // /user/:userId
        name: RouteNames.userDetail,
        builder: (context, state) {
          final userId = state.pathParameters['userId']!;
          return UserProfilePage(userId: userId);
        },
      ),
      GoRoute(
        // /post/detail/:postId
        path: RoutePaths.postDetail,
        name: RouteNames.postDetail,
        builder: (context, state) {
          final postId = state.pathParameters['postId']!;
          return PostDetailPage(postId: postId);
        },
        routes: [
          // /post/detail/:postId/edit
          GoRoute(
            path: RoutePaths.postEdit,
            name: RouteNames.postEdit,
            builder: (context, state) {
              final postId = state.pathParameters['postId'];
              return PostFormPage(postId: postId);
            },
          ),
        ],
      ),

      // Bottom Navigation Bar를 포함하는 ShellRoute
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // Post tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                // /post
                path: RoutePaths.post,
                name: RouteNames.post,
                builder: (context, state) {
                  return const PostPage();
                },
              ),
            ],
          ),

          // Search tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                // /search
                path: RoutePaths.search,
                name: RouteNames.search,
                builder: (context, state) {
                  return const SearchPage();
                },
              ),
            ],
          ),

          // Profile tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                // /profile
                path: RoutePaths.profile,
                name: RouteNames.profile,
                builder: (context, state) {
                  return const MyProfilePage();
                },
                routes: [
                  GoRoute(
                    // /profile/edit
                    path: RoutePaths.profileEdit,
                    name: RouteNames.profileEdit,
                    builder: (context, state) {
                      final profileBloc = state.extra as ProfileBloc;
                      return BlocProvider.value(
                        value: profileBloc,
                        child: const EditProfilePage(),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => ErrorPage(error: state.error),
  );
}
// GoRouter createRouter(AuthenticationBloc authBloc) {
//   return GoRouter(
//     initialLocation: RoutePaths.splash,
//     refreshListenable: GoRouterRefreshStream(authBloc.stream),
//     redirect: (BuildContext context, GoRouterState state) {
//       // final wasRefreshed = ref.read(authEventFlagProvider);
//       // if (wasRefreshed) {
//       //   ref.read(authEventFlagProvider.notifier).clear();
//       //   return null; // ✅ redirect 하지 않음
//       // }
//       final authStatus = authBloc.state.status;
//       final String location = state.matchedLocation;

//       final isSplash = location == RoutePaths.splash;
//       final isAuthRoute =
//           location == RoutePaths.login || location == RoutePaths.signup;

//       // 1. 인증 상태가 아직 확인되지 않은 경우
//       if (authStatus == AuthenticationStatus.unknown) {
//         // 아직 초기값이 없거나 로딩 중
//         // Splash 화면이 아니면 Splash 화면으로, Splash 화면이면 그대로 둠
//         return isSplash ? null : RoutePaths.splash;
//       }

//       // 2. 인증된 경우
//       if (authStatus == AuthenticationStatus.authenticated) {
//         // Splash나 인증 관련 페이지에 있다면 메인 페이지로
//         if (isSplash || isAuthRoute) return RoutePaths.post;
//       }
//       // 3. 인증 되지 않은 경우
//       else {
//         // Splash나 인증 관련 페이지가 아닌 다른 곳에 있다면 로그인 페이지로
//         if (!isAuthRoute) return RoutePaths.login;
//       }

//       return null;
//     },
//     routes: [
//       GoRoute(
//         path: RoutePaths.splash, // /splash
//         name: RouteNames.splash,
//         builder: (BuildContext context, GoRouterState state) {
//           return const SplashPage();
//         },
//       ),
//       GoRoute(
//         path: RoutePaths.login, // /login
//         name: RouteNames.login,
//         builder: (BuildContext context, GoRouterState state) {
//           return const LoginPage();
//         },
//       ),
//       GoRoute(
//         path: RoutePaths.signup, // /signup
//         name: RouteNames.signup,
//         builder: (BuildContext context, GoRouterState state) {
//           return const SignupPage();
//         },
//       ),
//       GoRoute(
//         path: RoutePaths.postCreate, // /create
//         name: RouteNames.postCreate,
//         // fullscreenDialog: true, // Modal 처럼 보이게 할 수 있음
//         builder: (context, state) => const PostFormPage(),
//       ),
//       GoRoute(
//         path: RoutePaths.userDetail, // /user/:userId
//         name: RouteNames.userDetail,
//         builder: (context, state) {
//           final userId = state.pathParameters['userId']!;
//           return UserProfilePage(userId: userId);
//         },
//       ),

//       // Bottom Navigation Bar를 포함하는 ShellRoute
//       StatefulShellRoute.indexedStack(
//         builder: (context, state, navigationShell) {
//           return ScaffoldWithNavBar(navigationShell: navigationShell);
//         },
//         branches: [
//           // Post tab
//           StatefulShellBranch(
//             routes: [
//               GoRoute(
//                 // /post
//                 path: RoutePaths.post,
//                 name: RouteNames.post,
//                 builder: (context, state) {
//                   return const PostPage();
//                 },
//                 routes: [
//                   GoRoute(
//                     // /post/detail/:postId
//                     path: RoutePaths.postDetail,
//                     name: RouteNames.postDetail,
//                     builder: (context, state) {
//                       final postId = state.pathParameters['postId']!;
//                       return PostDetailPage(postId: postId);
//                     },
//                     routes: [
//                       // /post/detail/:postId/edit
//                       GoRoute(
//                         path: RoutePaths.postEdit,
//                         name: RouteNames.postEdit,
//                         builder: (context, state) {
//                           final postId = state.pathParameters['postId'];
//                           return PostFormPage(postId: postId);
//                         },
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ],
//           ),

//           // Search tab
//           StatefulShellBranch(
//             routes: [
//               GoRoute(
//                 // /search
//                 path: RoutePaths.search,
//                 name: RouteNames.search,
//                 builder: (context, state) {
//                   return const SearchPage();
//                 },
//               ),
//             ],
//           ),

//           // Profile tab
//           StatefulShellBranch(
//             routes: [
//               GoRoute(
//                 // /profile
//                 path: RoutePaths.profile,
//                 name: RouteNames.profile,
//                 builder: (context, state) {
//                   return const MyProfilePage();
//                 },
//                 routes: [
//                   GoRoute(
//                     // /profile/edit
//                     path: RoutePaths.profileEdit,
//                     name: RouteNames.profileEdit,
//                     builder: (context, state) {
//                       final profileBloc = state.extra as ProfileBloc;
//                       return BlocProvider.value(
//                         value: profileBloc,
//                         child: const EditProfilePage(),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ],
//       ),
//     ],
//     errorBuilder: (context, state) => ErrorPage(error: state.error),
//   );
// }
// GoRouter createRouter(AuthenticationBloc authBloc) {
//   return GoRouter(
//     initialLocation: RoutePaths.splash,
//     refreshListenable: GoRouterRefreshStream(authBloc.stream),
//     redirect: (BuildContext context, GoRouterState state) {
//       // final wasRefreshed = ref.read(authEventFlagProvider);
//       // if (wasRefreshed) {
//       //   ref.read(authEventFlagProvider.notifier).clear();
//       //   return null; // ✅ redirect 하지 않음
//       // }
//       final authStatus = authBloc.state.status;
//       final String location = state.matchedLocation;

//       final isSplash = location == RoutePaths.splash;
//       final isAuthRoute =
//           location == RoutePaths.login || location == RoutePaths.signup;

//       // 1. 인증 상태가 아직 확인되지 않은 경우
//       if (authStatus == AuthenticationStatus.unknown) {
//         // 아직 초기값이 없거나 로딩 중
//         // Splash 화면이 아니면 Splash 화면으로, Splash 화면이면 그대로 둠
//         return isSplash ? null : RoutePaths.splash;
//       }

//       // 2. 인증된 경우
//       if (authStatus == AuthenticationStatus.authenticated) {
//         // Splash나 인증 관련 페이지에 있다면 메인 페이지로
//         if (isSplash || isAuthRoute) return RoutePaths.post;
//       }
//       // 3. 인증 되지 않은 경우
//       else {
//         // Splash나 인증 관련 페이지가 아닌 다른 곳에 있다면 로그인 페이지로
//         if (!isAuthRoute) return RoutePaths.login;
//       }

//       return null;
//     },
//     routes: [
//       GoRoute(
//         path: RoutePaths.splash, // /splash
//         name: RouteNames.splash,
//         builder: (BuildContext context, GoRouterState state) {
//           return const SplashPage();
//         },
//       ),
//       GoRoute(
//         path: RoutePaths.login, // /login
//         name: RouteNames.login,
//         builder: (BuildContext context, GoRouterState state) {
//           return const LoginPage();
//         },
//       ),
//       GoRoute(
//         path: RoutePaths.signup, // /signup
//         name: RouteNames.signup,
//         builder: (BuildContext context, GoRouterState state) {
//           return const SignupPage();
//         },
//       ),
//       GoRoute(
//         path: RoutePaths.postCreate, // /create
//         name: RouteNames.postCreate,
//         // fullscreenDialog: true, // Modal 처럼 보이게 할 수 있음
//         builder: (context, state) => const PostFormPage(),
//       ),
//       GoRoute(
//         path: RoutePaths.userDetail, // /user/:userId
//         name: RouteNames.userDetail,
//         builder: (context, state) {
//           final userId = state.pathParameters['userId']!;
//           return UserProfilePage(userId: userId);
//         },
//       ),

//       // Bottom Navigation Bar를 포함하는 ShellRoute
//       StatefulShellRoute.indexedStack(
//         builder: (context, state, navigationShell) {
//           return ScaffoldWithNavBar(navigationShell: navigationShell);
//         },
//         branches: [
//           // Post tab
//           StatefulShellBranch(
//             routes: [
//               GoRoute(
//                 // /post
//                 path: RoutePaths.post,
//                 name: RouteNames.post,
//                 builder: (context, state) {
//                   return const PostPage();
//                 },
//                 routes: [
//                   GoRoute(
//                     // /post/detail/:postId
//                     path: RoutePaths.postDetail,
//                     name: RouteNames.postDetail,
//                     builder: (context, state) {
//                       final postId = state.pathParameters['postId']!;
//                       return PostDetailPage(postId: postId);
//                     },
//                     routes: [
//                       // /post/detail/:postId/edit
//                       GoRoute(
//                         path: RoutePaths.postEdit,
//                         name: RouteNames.postEdit,
//                         builder: (context, state) {
//                           final postId = state.pathParameters['postId'];
//                           return PostFormPage(postId: postId);
//                         },
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ],
//           ),

//           // Search tab
//           StatefulShellBranch(
//             routes: [
//               GoRoute(
//                 // /search
//                 path: RoutePaths.search,
//                 name: RouteNames.search,
//                 builder: (context, state) {
//                   return const SearchPage();
//                 },
//                 routes: [
//                   GoRoute(
//                     // /search/detail/:postId
//                     path: RoutePaths.postDetail,
//                     name: RouteNames.searchPostDetail,
//                     builder: (context, state) {
//                       final postId = state.pathParameters['postId']!;
//                       return PostDetailPage(postId: postId);
//                     },
//                     routes: [
//                       GoRoute(
//                         // /search/detail/:postId/edit
//                         path: RoutePaths.postEdit,
//                         name: RouteNames.searchPostEdit,
//                         builder: (context, state) {
//                           final postId = state.pathParameters['postId'];
//                           return PostFormPage(postId: postId);
//                         },
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ],
//           ),

//           // Profile tab
//           StatefulShellBranch(
//             routes: [
//               GoRoute(
//                 // /profile
//                 path: RoutePaths.profile,
//                 name: RouteNames.profile,
//                 builder: (context, state) {
//                   return const MyProfilePage();
//                 },
//                 routes: [
//                   GoRoute(
//                     // /profile/edit
//                     path: RoutePaths.profileEdit,
//                     name: RouteNames.profileEdit,
//                     builder: (context, state) {
//                       final profileBloc = state.extra as ProfileBloc;
//                       return BlocProvider.value(
//                         value: profileBloc,
//                         child: const EditProfilePage(),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ],
//       ),
//     ],
//     errorBuilder: (context, state) => ErrorPage(error: state.error),
//   );
// }
