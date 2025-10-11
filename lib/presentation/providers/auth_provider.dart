import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/analytics/analytics_service.dart';
import '../../core/di/injection.dart';
import '../../core/error/failures.dart';
import '../../core/notifications/notification_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/auth_usecases.dart';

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
    state = state.copyWith(isLoading: true, error: null);

    final result = await _loginUseCase(email, password, rememberMe: rememberMe);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
        getIt<AnalyticsService>().logError(
          failure,
          context: {'email': email, 'event': 'login_failure'},
        );
      },
      (user) {
        state = state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          user: user,
        );
        getIt<AnalyticsService>().logEvent('login_success', params: {
          'user_id': user.id,
          'roles': user.roles.join(','),
        });
        getIt<AnalyticsService>().setUserId(user.id.toString());
        getIt<AnalyticsService>().setUserProperties({
          'roles': user.roles.join(','),
        });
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
    getIt<AnalyticsService>().logEvent('logout');
    getIt<AnalyticsService>().setUserId(null);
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
