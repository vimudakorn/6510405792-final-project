import '../constants/app_constants.dart';
import '../utils/jwt_decoder.dart';

/// Token validator with business logic
class TokenValidator {
  /// Check if token is valid
  bool isValid(String token) {
    if (token.isEmpty) return false;
    if (!_hasValidFormat(token)) return false;
    if (isExpired(token)) return false;
    return true;
  }

  /// Check if token has valid JWT format
  bool _hasValidFormat(String token) {
    try {
      final payload = JwtDecoder.decodePayload(token);
      return payload != null && payload.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Check if token is expired
  bool isExpired(String token) {
    return JwtDecoder.isTokenExpired(token);
  }

  /// Check if token will expire soon (within refresh buffer)
  bool willExpireSoon(String token) {
    try {
      final expiryDate = JwtDecoder.getTokenExpirationDate(token);
      if (expiryDate == null) return true;

      final now = DateTime.now();
      final bufferTime = Duration(seconds: AppConstants.tokenRefreshBuffer);
      final refreshThreshold = expiryDate.subtract(bufferTime);

      return now.isAfter(refreshThreshold);
    } catch (e) {
      return true;
    }
  }

  /// Get remaining time before token expires (in seconds)
  int? getRemainingSeconds(String token) {
    try {
      final expiryDate = JwtDecoder.getTokenExpirationDate(token);
      if (expiryDate == null) return null;

      final now = DateTime.now();
      final difference = expiryDate.difference(now);

      return difference.inSeconds > 0 ? difference.inSeconds : 0;
    } catch (e) {
      return null;
    }
  }

  /// Extract user ID from token
  String? getUserId(String token) {
    try {
      final payload = JwtDecoder.decodePayload(token);
      return payload?['sub'] as String? ?? payload?['userId'] as String?;
    } catch (e) {
      return null;
    }
  }

  /// Extract email from token
  String? getEmail(String token) {
    try {
      final payload = JwtDecoder.decodePayload(token);
      return payload?['email'] as String?;
    } catch (e) {
      return null;
    }
  }

  /// Extract roles from token
  List<String> getRoles(String token) {
    try {
      final payload = JwtDecoder.decodePayload(token);
      final roles = payload?['roles'];

      if (roles is List) {
        return roles.map((r) => r.toString()).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }
}
