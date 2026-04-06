import 'package:freezed_annotation/freezed_annotation.dart';

part 'register_state.freezed.dart';

/// Registration state using Freezed union types
@freezed
class RegisterState with _$RegisterState {
  /// Initial state (form ready to fill)
  const factory RegisterState.initial() = _Initial;

  /// Loading state (registering user)
  const factory RegisterState.loading() = _Loading;

  /// Success state (registration successful)
  const factory RegisterState.success() = _Success;

  /// Error state (registration failed)
  const factory RegisterState.error(String message) = _Error;
}

/// Extension methods for RegisterState
extension RegisterStateExtension on RegisterState {
  /// Check if state is loading
  bool get isLoading => maybeWhen(loading: () => true, orElse: () => false);

  /// Check if state is success
  bool get isSuccess => maybeWhen(success: () => true, orElse: () => false);

  /// Check if state has error
  bool get hasError => maybeWhen(error: (_) => true, orElse: () => false);

  /// Get error message if any
  String? get errorMessage =>
      maybeWhen(error: (message) => message, orElse: () => null);
}
