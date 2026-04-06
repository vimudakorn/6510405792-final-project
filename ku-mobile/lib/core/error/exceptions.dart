/// Base exception class for app-specific exceptions
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() {
    final codeStr = code != null ? ' (Code: $code)' : '';
    return 'AppException: $message$codeStr';
  }
}

/// Network-related exceptions
class NetworkException extends AppException {
  NetworkException({
    String message = 'No internet connection',
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);

  @override
  String toString() => 'NetworkException: $message';
}

/// Server-related exceptions
class ServerException extends AppException {
  final int? statusCode;

  ServerException({
    required String message,
    this.statusCode,
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);

  @override
  String toString() {
    final statusStr = statusCode != null ? ' (Status: $statusCode)' : '';
    return 'ServerException: $message$statusStr';
  }
}

/// Authentication-related exceptions
class AuthException extends AppException {
  AuthException({required String message, String? code, dynamic originalError})
    : super(message, code: code, originalError: originalError);

  @override
  String toString() => 'AuthException: $message';
}

/// Validation-related exceptions
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  ValidationException({
    required String message,
    this.fieldErrors,
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);

  @override
  String toString() {
    if (fieldErrors != null && fieldErrors!.isNotEmpty) {
      return 'ValidationException: $message\nFields: ${fieldErrors!.keys.join(", ")}';
    }
    return 'ValidationException: $message';
  }
}

/// Cache-related exceptions
class CacheException extends AppException {
  CacheException({required String message, String? code, dynamic originalError})
    : super(message, code: code, originalError: originalError);

  @override
  String toString() => 'CacheException: $message';
}

/// Not found exceptions (404)
class NotFoundException extends AppException {
  final String? resourceType;
  final String? resourceId;

  NotFoundException({
    required String message,
    this.resourceType,
    this.resourceId,
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);

  @override
  String toString() {
    if (resourceType != null && resourceId != null) {
      return 'NotFoundException: $resourceType with ID $resourceId not found';
    }
    return 'NotFoundException: $message';
  }
}

/// Permission-related exceptions (403)
class PermissionException extends AppException {
  final String? requiredPermission;

  PermissionException({
    String message = 'You do not have permission to perform this action',
    this.requiredPermission,
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);

  @override
  String toString() {
    if (requiredPermission != null) {
      return 'PermissionException: $message (Required: $requiredPermission)';
    }
    return 'PermissionException: $message';
  }
}

/// Timeout exceptions
class TimeoutException extends AppException {
  final Duration? timeout;

  TimeoutException({
    String message = 'Operation timed out',
    this.timeout,
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);

  @override
  String toString() {
    if (timeout != null) {
      return 'TimeoutException: $message (Timeout: ${timeout!.inSeconds}s)';
    }
    return 'TimeoutException: $message';
  }
}

/// Parse-related exceptions
class ParseException extends AppException {
  ParseException({required String message, String? code, dynamic originalError})
    : super(message, code: code, originalError: originalError);

  @override
  String toString() => 'ParseException: $message';
}

/// Storage-related exceptions
class StorageException extends AppException {
  StorageException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);

  @override
  String toString() => 'StorageException: $message';
}

/// Rate limit exceptions (429)
class RateLimitException extends AppException {
  final Duration? retryAfter;

  RateLimitException({
    String message = 'Too many requests. Please try again later',
    this.retryAfter,
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);

  @override
  String toString() {
    if (retryAfter != null) {
      return 'RateLimitException: $message (Retry after: ${retryAfter!.inSeconds}s)';
    }
    return 'RateLimitException: $message';
  }
}

/// Conflict exceptions (409)
class ConflictException extends AppException {
  ConflictException({
    required String message,
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);

  @override
  String toString() => 'ConflictException: $message';
}
