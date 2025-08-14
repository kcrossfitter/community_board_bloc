import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// import '../../../features/auth/presentation/blocs/authentication/authentication_bloc.dart';
import '../../../features/post/domain/entities/post_display.dart';
import '../../../features/post/domain/usecases/get_post_detail_usecase.dart';

part 'realtime_event.dart';
part 'realtime_state.dart';

@injectable
class RealtimeBloc extends Bloc<RealtimeEvent, RealtimeState> {
  RealtimeBloc({
    required SupabaseClient supabaseClient,
    required GetPostDetailUseCase getPostDetailUseCase,
  }) : _supabaseClient = supabaseClient,
       _getPostDetailUseCase = getPostDetailUseCase,
       super(const RealtimeInitial()) {
    on<RealtimeConnectionRequested>(_onConnectionRequested);
    on<RealtimeDisconnectionRequested>(_onDisconnectionRequested);
    on<_RealtimePostReceived>(_onRealtimePostReceived);
    on<_RealtimeConnectionFailed>(_onRealtimeConnectionFailed);

    // Supabase 인증 stream을 직접 구독
    _authSubscription = _supabaseClient.auth.onAuthStateChange.listen(
      _handleAuthStateChange,
    );

    // 앱 시작 시 현재 로그인 상태를 확인하여 연결 시도
    if (_supabaseClient.auth.currentUser != null) {
      add(RealtimeConnectionRequested());
    }
  }

  final SupabaseClient _supabaseClient;
  final GetPostDetailUseCase _getPostDetailUseCase;
  RealtimeChannel? _channel;
  StreamSubscription<AuthState>? _authSubscription;

  void _handleAuthStateChange(AuthState authState) {
    final event = authState.event;
    final session = authState.session;

    if (event == AuthChangeEvent.signedIn ||
        (event == AuthChangeEvent.initialSession && session != null)) {
      add(RealtimeConnectionRequested());
    } else if (event == AuthChangeEvent.signedOut) {
      add(RealtimeDisconnectionRequested());
    }
  }

  Future<void> _onConnectionRequested(
    RealtimeConnectionRequested event,
    Emitter<RealtimeState> emit,
  ) async {
    if (_channel != null) return;

    _channel = _supabaseClient.channel('public:posts');
    _channel!
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'posts',
          callback: (PostgresChangePayload payload) async {
            final postId = payload.newRecord['id'];
            if (postId != null) {
              final result = await _getPostDetailUseCase(postId as String);
              result.fold(
                (failure) => null, // 실패 시 무시
                (post) {
                  add(_RealtimePostReceived(post: post));
                },
              );
            }
          },
        )
        .subscribe((RealtimeSubscribeStatus status, Object? error) {
          if (status == RealtimeSubscribeStatus.subscribed) {
            print('Realtime Channel Subscribed');
          }
          if (status == RealtimeSubscribeStatus.channelError && error != null) {
            add(_RealtimeConnectionFailed(error));
          }
        });
  }

  void _onDisconnectionRequested(
    RealtimeDisconnectionRequested event,
    Emitter<RealtimeState> emit,
  ) {
    if (_channel != null) {
      _supabaseClient.removeChannel(_channel!);
      _channel = null;
      print('Realtime Channel Unsubscribed');
    }
  }

  void _onRealtimePostReceived(
    _RealtimePostReceived event,
    Emitter<RealtimeState> emit,
  ) {
    // 새 게시물을 받았음을 UI에 알림
    emit(RealtimeNewPostArrived(post: event.post));
    // 알림 후에는 다시 초기 상태로 돌아가야 다음 이벤트를 받을 수 있음
    emit(const RealtimeInitial());
  }

  void _onRealtimeConnectionFailed(
    _RealtimeConnectionFailed event,
    Emitter<RealtimeState> emit,
  ) {
    emit(RealtimeConnectionFailure(message: event.error.toString()));
  }

  @override
  Future<void> close() {
    _channel?.unsubscribe();
    _authSubscription?.cancel();
    return super.close();
  }
}

/// RealtimeBloc이 AuthenticationBloc의 상태에 depend 하는 방식
// @injectable
// class RealtimeBloc extends Bloc<RealtimeEvent, RealtimeState> {
//   RealtimeBloc({
//     required SupabaseClient supabaseClient,
//     required GetPostDetailUseCase getPostDetailUseCase,
//     required AuthenticationBloc authenticationBloc,
//   }) : _supabaseClient = supabaseClient,
//        _getPostDetailUseCase = getPostDetailUseCase,
//        _authenticationBloc = authenticationBloc,
//        super(const RealtimeInitial()) {
//     on<RealtimeConnectionRequested>(_onConnectionRequested);
//     on<RealtimeDisconnectionRequested>(_onDisconnectionRequested);
//     on<_RealtimePostReceived>(_onRealtimePostReceived);

//     _authSubscription = _authenticationBloc.stream.listen((
//       AuthenticationState authState,
//     ) {
//       if (authState.status == AuthenticationStatus.authenticated) {
//         add(RealtimeConnectionRequested());
//       } else {
//         add(RealtimeDisconnectionRequested());
//       }
//     });
//   }

//   final SupabaseClient _supabaseClient;
//   final GetPostDetailUseCase _getPostDetailUseCase;
//   final AuthenticationBloc _authenticationBloc;
//   RealtimeChannel? _channel;
//   StreamSubscription? _authSubscription;

//   Future<void> _onConnectionRequested(
//     RealtimeConnectionRequested event,
//     Emitter<RealtimeState> emit,
//   ) async {
//     if (_channel != null) return;

//     _channel = _supabaseClient.channel('public:posts');
//     _channel!
//         .onPostgresChanges(
//           event: PostgresChangeEvent.insert,
//           schema: 'public',
//           table: 'posts',
//           callback: (PostgresChangePayload payload) async {
//             final postId = payload.newRecord['id'];
//             if (postId != null) {
//               final result = await _getPostDetailUseCase(postId as String);
//               result.fold(
//                 (failure) => null, // 실패 시 무시
//                 (post) {
//                   add(_RealtimePostReceived(post: post));
//                 },
//               );
//             }
//           },
//         )
//         .subscribe((RealtimeSubscribeStatus status, Object? error) {
//           if (status == RealtimeSubscribeStatus.subscribed) {
//             print('Realtime Channel Subscribed');
//           }
//           if (status == RealtimeSubscribeStatus.channelError && error != null) {
//             emit(RealtimeConnectionFailure(message: error.toString()));
//           }
//         });
//   }

//   void _onDisconnectionRequested(
//     RealtimeDisconnectionRequested event,
//     Emitter<RealtimeState> emit,
//   ) {
//     if (_channel != null) {
//       _supabaseClient.removeChannel(_channel!);
//       _channel = null;
//       print('Realtime Channel Unsubscribed');
//     }
//   }

//   void _onRealtimePostReceived(
//     _RealtimePostReceived event,
//     Emitter<RealtimeState> emit,
//   ) {
//     // 새 게시물을 받았음을 UI에 알림
//     emit(RealtimeNewPostArrived(post: event.post));
//     // 알림 후에는 다시 초기 상태로 돌아가야 다음 이벤트를 받을 수 있음
//     emit(const RealtimeInitial());
//   }

//   @override
//   Future<void> close() {
//     _channel?.unsubscribe();
//     _authSubscription?.cancel();
//     return super.close();
//   }
// }
