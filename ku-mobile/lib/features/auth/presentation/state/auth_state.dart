import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_state.freezed.dart';

/// Authentication state using Freezed union types
@freezed
class AuthState with _$AuthState {
  /// Initial state (app just started)
  const factory AuthState.initial() = _Initial;

  /// Loading state (checking auth, logging in, etc.)
  const factory AuthState.loading() = _Loading;

  /// Authenticated state (user is logged in)
  const factory AuthState.authenticated() = _Authenticated;

  /// Unauthenticated state (user is not logged in)
  const factory AuthState.unauthenticated() = _Unauthenticated;

  /// Error state (login failed, network error, etc.)
  const factory AuthState.error(String message) = _Error;
}

/// Extension methods for AuthState
extension AuthStateExtension on AuthState {
  /// Check if state is authenticated
  bool get isAuthenticated =>
      maybeWhen(authenticated: () => true, orElse: () => false);

  /// Check if state is loading
  bool get isLoading => maybeWhen(loading: () => true, orElse: () => false);

  /// Check if state is unauthenticated
  bool get isUnauthenticated =>
      maybeWhen(unauthenticated: () => true, orElse: () => false);

  /// Check if state has error
  bool get hasError => maybeWhen(error: (_) => true, orElse: () => false);

  /// Get error message if any
  String? get errorMessage =>
      maybeWhen(error: (message) => message, orElse: () => null);
}
