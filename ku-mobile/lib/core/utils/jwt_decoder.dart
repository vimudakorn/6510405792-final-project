import 'dart:convert';

class JwtDecoder {
  /// Decode JWT token and return payload as Map
  static Map<String, dynamic>? decodePayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return null;
      }

      final payload = parts[1];
      var normalized = base64Url.normalize(payload);
      var resp = utf8.decode(base64Url.decode(normalized));
      return json.decode(resp) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Check if token is expired
  static bool isTokenExpired(String token) {
    final payload = decodePayload(token);
    if (payload == null) return true;

    final exp = payload['exp'];
    if (exp == null) return true;

    final expirationDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    return DateTime.now().isAfter(expirationDate);
  }

  /// Get token expiration date
  static DateTime? getTokenExpirationDate(String token) {
    final payload = decodePayload(token);
    if (payload == null) return null;

    final exp = payload['exp'];
    if (exp == null) return null;

    return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
  }

  /// Get user ID from token
  static String? getUserId(String token) {
    final payload = decodePayload(token);
    return payload?['id']?.toString();
  }

  /// Get user email from token
  static String? getUserEmail(String token) {
    final payload = decodePayload(token);
    return payload?['sub'] as String?;
  }

  /// Get user roles from token
  static List<String> getUserRoles(String token) {
    final payload = decodePayload(token);
    if (payload == null) return [];

    final roles = payload['roles'];
    if (roles is List) {
      return List<String>.from(roles);
    }
    return [];
  }

  /// Get employee ID from token
  static int? getEmployeeId(String token) {
    final payload = decodePayload(token);
    if (payload == null) return null;

    final employeeId = payload['employeeId'];
    if (employeeId != null) {
      return int.tryParse(employeeId.toString());
    }
    return null;
  }
}
