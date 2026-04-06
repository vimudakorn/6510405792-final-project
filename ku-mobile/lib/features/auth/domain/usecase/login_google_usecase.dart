import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/auth/domain/entities/token.dart';
import 'package:mobile_app/features/auth/domain/repositories/auth_repository.dart';

class LoginGoogleUseCase {
  final AuthRepository repository;

  LoginGoogleUseCase(this.repository);

  Future<Result<Token>> call(String idToken) async {
    if (idToken.isEmpty) {
      return Result.failure(ValidationFailure(message: 'Invalid id token'));
    }

    return repository.loginGoogle(idToken: idToken);
  }
}
