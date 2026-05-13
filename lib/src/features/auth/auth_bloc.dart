import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/session_expired_bus.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';

enum AuthStatus { unknown, unauthenticated, authenticating, authenticated }

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired();
}

class AuthState extends Equatable {
  const AuthState({required this.status, this.user, this.errorMessage});

  const AuthState.unknown()
    : status = AuthStatus.unknown,
      user = null,
      errorMessage = null;

  const AuthState.unauthenticated({this.errorMessage})
    : status = AuthStatus.unauthenticated,
      user = null;

  const AuthState.authenticating()
    : status = AuthStatus.authenticating,
      user = null,
      errorMessage = null;

  const AuthState.authenticated(this.user)
    : status = AuthStatus.authenticated,
      errorMessage = null;

  final AuthStatus status;
  final AppUser? user;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, user, errorMessage];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthRepository authRepository,
    required SessionExpiredBus sessionExpiredBus,
  }) : _authRepository = authRepository,
       super(const AuthState.unknown()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthSessionExpired>(_onSessionExpired);

    _sessionSubscription = sessionExpiredBus.stream.listen(
      (_) => add(const AuthSessionExpired()),
    );
  }

  final AuthRepository _authRepository;
  late final StreamSubscription<void> _sessionSubscription;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final session = await _authRepository.restoreSession();
    if (session == null) {
      emit(const AuthState.unauthenticated());
      return;
    }
    emit(AuthState.authenticated(session.user));
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (event.email.trim().isEmpty || event.password.isEmpty) {
      emit(
        const AuthState.unauthenticated(
          errorMessage: 'Enter your email and password.',
        ),
      );
      return;
    }

    emit(const AuthState.authenticating());
    try {
      final session = await _authRepository.login(
        email: event.email.trim(),
        password: event.password,
      );
      emit(AuthState.authenticated(session.user));
    } on AppException catch (error) {
      emit(AuthState.unauthenticated(errorMessage: error.message));
    } catch (_) {
      emit(
        const AuthState.unauthenticated(
          errorMessage: 'Sign in failed. Please try again.',
        ),
      );
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.logout();
    emit(const AuthState.unauthenticated());
  }

  Future<void> _onSessionExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.logout();
    emit(
      const AuthState.unauthenticated(
        errorMessage: 'Your session expired. Please sign in again.',
      ),
    );
  }

  @override
  Future<void> close() {
    _sessionSubscription.cancel();
    return super.close();
  }
}
