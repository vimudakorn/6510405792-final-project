import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/auth/domain/entities/token.dart';

part 'token_response.freezed.dart';

@freezed
class TokenResponse with _$TokenResponse {
  const factory TokenResponse({
    required String accessToken,
    required String refreshToken,
  }) = _TokenResponse;

  const TokenResponse._();

  /// When `data` also contains other fields, returns tokens only if both keys exist.
  /// Supports flat snake_case, flat camelCase, or nested `tokens` map (same rules).
  static TokenResponse? tryParseInline(Map<String, dynamic> json) {
    String? nonEmptyStr(dynamic v) =>
        v is String && v.isNotEmpty ? v : null;

    TokenResponse? fromKeys(Map<String, dynamic> m, String aKey, String rKey) {
      final access = nonEmptyStr(m[aKey]);
      final refresh = nonEmptyStr(m[rKey]);
      if (access != null && refresh != null) {
        return TokenResponse(accessToken: access, refreshToken: refresh);
      }
      return null;
    }

    final snake = fromKeys(json, 'access_token', 'refresh_token');
    if (snake != null) return snake;

    final camel = fromKeys(json, 'accessToken', 'refreshToken');
    if (camel != null) return camel;

    final nested = json['tokens'];
    if (nested is Map<String, dynamic>) {
      return tryParseInline(nested);
    }

    return null;
  }

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    return TokenResponse(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
    );
  }

  Token toEntity() {
    return Token(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }
}
