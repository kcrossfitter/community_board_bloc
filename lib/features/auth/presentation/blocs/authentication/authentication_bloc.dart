import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../../core/usecase/usecase.dart';
import '../../../domain/usecases/logout_usecase.dart';

part 'authentication_event.dart';
part 'authentication_state.dart';

@singleton
class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  AuthenticationBloc({
    required SupabaseClient supabaseClient,
    required LogoutUseCase logoutUseCase,
  }) : _supabaseClient = supabaseClient,
       _logoutUseCase = logoutUseCase,
       super(const AuthenticationState.unknown()) {
    _authStateSubscription = _supabaseClient.auth.onAuthStateChange.listen((
      AuthState authState,
    ) {
      add(_AuthenticationStatusChanged(authState.session?.user));
    });

    on<_AuthenticationStatusChanged>(_onAuthenticationStatusChanged);
    on<AuthenticationLogoutRequested>(_onLogoutRequested);
  }

  final SupabaseClient _supabaseClient;
  final LogoutUseCase _logoutUseCase;
  StreamSubscription<AuthState>? _authStateSubscription;

  void _onAuthenticationStatusChanged(
    _AuthenticationStatusChanged event,
    Emitter<AuthenticationState> emit,
  ) {
    if (event.user != null) {
      emit(AuthenticationState.authenticated(event.user!));
    } else {
      emit(const AuthenticationState.unauthenticated());
    }
  }

  Future<void> _onLogoutRequested(
    AuthenticationLogoutRequested event,
    Emitter<AuthenticationState> emit,
  ) async {
    await _logoutUseCase(const NoParams());
    // 로그아웃 후에는 스트림이 unauthenticated 상태를 자동으로 emit
  }

  @disposeMethod
  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}
