import 'package:freezed_annotation/freezed_annotation.dart';

part 'register_store_state.freezed.dart';

/// Register store state using Freezed union types
@freezed
class RegisterStoreState with _$RegisterStoreState {
  /// Initial state (form ready to fill)
  const factory RegisterStoreState.initial() = _Initial;

  /// Loading state (registering store)
  const factory RegisterStoreState.loading() = _Loading;

  /// Success state (registration successful)
  const factory RegisterStoreState.success() = _Success;

  /// Error state (registration failed)
  const factory RegisterStoreState.error(String message) = _Error;
}

/// Extension methods for RegisterStoreState
extension RegisterStoreStateExtension on RegisterStoreState {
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
