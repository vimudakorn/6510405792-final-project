import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_login_request.freezed.dart';

@freezed
class AuthLoginRequest with _$AuthLoginRequest {
  const factory AuthLoginRequest({
    required String email,
    required String password,
  }) = _AuthLoginRequest;

  const AuthLoginRequest._();

  Map<String, dynamic> toJson() {
    return {'email': email, 'password': password};
  }
}
