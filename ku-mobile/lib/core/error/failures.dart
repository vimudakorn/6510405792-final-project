import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// Failure union type using Freezed
@freezed
class Failure with _$Failure {
  /// Network failure (no internet connection)
  const factory Failure.network({
    @Default('No internet connection') String message,
  }) = NetworkFailure;
  
  /// Server failure (API errors)
  const factory Failure.server({
    required String message,
    int? statusCode,
  }) = ServerFailure;
  
  /// Authentication failure (login/token errors)
  const factory Failure.auth({
    @Default('Authentication failed') String message,
    int? statusCode,
  }) = AuthFailure;
  
  /// Validation failure (invalid input)
  const factory Failure.validation({
    required String message,
    Map<String, String>? fieldErrors,
  }) = ValidationFailure;
  
  /// Cache failure (local storage errors)
  const factory Failure.cache({
    required String message,
  }) = CacheFailure;
  
  /// Not found failure (404)
  const factory Failure.notFound({
    @Default('Resource not found') String message,
    String? resourceType,
    String? resourceId,
  }) = NotFoundFailure;
  
  /// Permission failure (403)
  const factory Failure.permission({
    @Default('You do not have permission to perform this action') String message,
    String? requiredPermission,
  }) = PermissionFailure;
  
  /// Timeout failure
  const factory Failure.timeout({
    @Default('Operation timed out') String message,
    int? timeoutSeconds,
  }) = TimeoutFailure;
  
  /// Parse failure (JSON/data parsing errors)
  const factory Failure.parse({
    required String message,
  }) = ParseFailure;
  
  /// Storage failure (file system errors)
  const factory Failure.storage({
    required String message,
  }) = StorageFailure;
  
  /// Rate limit failure (429)
  const factory Failure.rateLimit({
    @Default('Too many requests. Please try again later') String message,
    int? retryAfterSeconds,
  }) = RateLimitFailure;
  
  /// Conflict failure (409)
  const factory Failure.conflict({
    required String message,
  }) = ConflictFailure;
  
  /// Unexpected/Unknown failure
  const factory Failure.unexpected({
    required String message,
  }) = UnexpectedFailure;
}

/// Extension methods for Failure
extension FailureExtension on Failure {
  /// Get user-friendly message
  String get userMessage {
    return when(
      network: (message) => 'กรุณาตรวจสอบการเชื่อมต่ออินเทอร์เน็ต',
      server: (message, statusCode) {
        if (statusCode == 500) {
          return 'เซิร์ฟเวอร์มีปัญหา กรุณาลองใหม่อีกครั้งภายหลัง';
        } else if (statusCode == 503) {
          return 'เซิร์ฟเวอร์ไม่สามารถให้บริการได้ในขณะนี้';
        }
        return message;
      },
      auth: (message, statusCode) => 'อีเมลหรือรหัสผ่านไม่ถูกต้อง',
      validation: (message, fieldErrors) => message,
      cache: (message) => 'เกิดข้อผิดพลาดในการโหลดข้อมูล',
      notFound: (message, resourceType, resourceId) =>
          'ไม่พบข้อมูลที่ค้นหา',
      permission: (message, requiredPermission) =>
          'คุณไม่มีสิทธิ์ในการเข้าถึงข้อมูลนี้',
      timeout: (message, timeoutSeconds) =>
          'การเชื่อมต่อหมดเวลา กรุณาลองใหม่อีกครั้ง',
      parse: (message) => 'เกิดข้อผิดพลาดในการประมวลผลข้อมูล',
      storage: (message) => 'เกิดข้อผิดพลาดในการบันทึกข้อมูล',
      rateLimit: (message, retryAfterSeconds) {
        if (retryAfterSeconds != null) {
          return 'คำขอมากเกินไป กรุณารอ $retryAfterSeconds วินาทีแล้วลองใหม่';
        }
        return 'คำขอมากเกินไป กรุณาลองใหม่ภายหลัง';
      },
      conflict: (message) => 'ข้อมูลมีการเปลี่ยนแปลง กรุณาลองใหม่อีกครั้ง',
      unexpected: (message) => 'เกิดข้อผิดพลาดที่ไม่คาดคิด',
    );
}

  /// Check if failure is network-related
  bool get isNetworkFailure => maybeWhen(
        network: (_) => true,
        orElse: () => false,
      );
  
  /// Check if failure is auth-related
  bool get isAuthFailure => maybeWhen(
        auth: (_, __) => true,
        orElse: () => false,
      );
  
  /// Check if failure is server-related
  bool get isServerFailure => maybeWhen(
        server: (_, __) => true,
        orElse: () => false,
      );
  
  /// Check if failure is validation-related
  bool get isValidationFailure => maybeWhen(
        validation: (_, __) => true,
        orElse: () => false,
      );
}
