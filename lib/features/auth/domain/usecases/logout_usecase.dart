import 'package:getlead_hq/features/auth/domain/repositories/login_repository.dart';

class LogoutUseCase {
  final LoginRepository _repository;

  LogoutUseCase(this._repository);

  Future<void> call() => _repository.logout();
}
