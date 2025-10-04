import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/di/injection.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../core/notifications/notification_service.dart';

part 'auth_provider.g.dart';

// Auth state class
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final User? user;
  final String? error;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.user,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    User? user,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error ?? this.error,
    );
  }
}

// Auth provider
@Riverpod(keepAlive: true)
class Auth extends _$Auth {
  late final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  late final GetCurrentUserUseCase _getCurrentUserUseCase;
  late final LoginUseCase _loginUseCase;
  late final RegisterUseCase _registerUseCase;
  late final LogoutUseCase _logoutUseCase;
  late final ForgotPasswordUseCase _forgotPasswordUseCase;

  @override
  AuthState build() {
    _checkAuthStatusUseCase = getIt<CheckAuthStatusUseCase>();
    _getCurrentUserUseCase = getIt<GetCurrentUserUseCase>();
    _loginUseCase = getIt<LoginUseCase>();
    _registerUseCase = getIt<RegisterUseCase>();
    _logoutUseCase = getIt<LogoutUseCase>();
    _forgotPasswordUseCase = getIt<ForgotPasswordUseCase>();

    // Check initial auth status when the provider is first created.
    checkInitialAuthStatus();

    return const AuthState(isLoading: true); // Start in loading state
  }

  Future<void> login(String email, String password, {bool rememberMe = false}) async {
    print('🔐 LOGIN: Starting login for $email');
    state = state.copyWith(isLoading: true, error: null);

    final result = await _loginUseCase(email, password, rememberMe: rememberMe);

    result.fold(
      (failure) {
        print('❌ LOGIN: Failed - ${failure.message}');
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (user) {
        print('✅ LOGIN: Success - user: ${user.name}, roles: ${user.roles}');
        state = state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          user: user,
        );
        print('✅ LOGIN: State updated - isAuthenticated: ${state.isAuthenticated}');
      },
    );
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _registerUseCase(name, email, password);

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (user) => state = state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        user: user,
      ),
    );
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);

    try {
      await getIt<NotificationService>().unregisterToken();
    } catch (_) {
      // Ignore errors while best-effort unregistering the token
    }

    final result = await _logoutUseCase();

    result.fold(
      (failure) => state = const AuthState(
        isAuthenticated: false,
        isLoading: false,
      ), // Even if logout fails, clear local state
      (_) => state = const AuthState(
        isAuthenticated: false,
        isLoading: false,
      ),
    );
  }

  Future<void> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _forgotPasswordUseCase(email);

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        error: failure.message,
      ),
      (_) => state = state.copyWith(isLoading: false),
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  Future<void> checkInitialAuthStatus() async {
    try {
      final isAuthenticated = await _checkAuthStatusUseCase();
      if (isAuthenticated) {
        final userResult = await _getCurrentUserUseCase();
        userResult.fold(
          (failure) {
            state = const AuthState(isAuthenticated: false, isLoading: false);
          },
          (user) {
            state = AuthState(isAuthenticated: true, isLoading: false, user: user);
          },
        );
      } else {
        state = const AuthState(isAuthenticated: false, isLoading: false);
      }
    } catch (e) {
      state = const AuthState(isAuthenticated: false, isLoading: false);
    }
  }
}
