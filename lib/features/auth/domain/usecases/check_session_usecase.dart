import 'package:getlead_hq/features/auth/domain/repositories/login_repository.dart';

class CheckSessionUseCase {
  final LoginRepository _repository;

  CheckSessionUseCase(this._repository);

  Future<bool> call() => _repository.hasSession();
}
