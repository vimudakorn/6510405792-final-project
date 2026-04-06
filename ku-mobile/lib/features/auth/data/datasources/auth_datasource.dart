import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/auth/data/models/request/auth_google_login_request.dart';
import 'package:mobile_app/features/auth/data/models/request/auth_login_request.dart';
import 'package:mobile_app/features/auth/data/models/request/auth_register_request.dart';
import 'package:mobile_app/features/auth/data/models/response/token_response.dart';

abstract class AuthDataSource {
  Future<ResponseVo<TokenResponse>> login({required AuthLoginRequest request});

  Future<ResponseVo<TokenResponse>> googleLogin({
    required AuthGoogleLoginRequest request,
  });

  Future<ResponseVo<TokenResponse>> refreshToken({
    required String refreshToken,
  });

  Future<ResponseVo<TokenResponse>> register({required AuthRegisterRequest request});
}
