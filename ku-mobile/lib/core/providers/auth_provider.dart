/// Re-exports for Auth feature
///
/// This file provides convenient imports for auth-related providers
/// that are commonly used across multiple features.
///
/// Usage:
/// ```dart
/// import 'package:mobile_app/core/providers/auth_provider.dart';
///
/// // Now you can use:
/// // - authControllerProvider
/// // - registerControllerProvider
/// // - AuthState and its extension methods
/// // - RegisterState and its extension methods
/// ```

// Export auth controller (includes generated provider)
export '../../features/auth/presentation/controllers/auth_controller.dart';

// Export register controller (includes generated provider)
export '../../features/auth/presentation/controllers/register_controller.dart';

// Export auth state (includes union types and extensions)
export '../../features/auth/presentation/state/auth_state.dart';

// Export register state (includes union types and extensions)
export '../../features/auth/presentation/state/register_state.dart';
