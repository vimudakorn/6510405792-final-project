import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_google_login_request.freezed.dart';

@freezed
class AuthGoogleLoginRequest with _$AuthGoogleLoginRequest {
  const factory AuthGoogleLoginRequest({required String idToken}) =
      _AuthGoogleLoginRequest;

  const AuthGoogleLoginRequest._();

  Map<String, dynamic> toJson() {
    return {'id_token': idToken};
  }
}
