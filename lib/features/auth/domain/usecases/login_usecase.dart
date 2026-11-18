import 'package:getlead_hq/features/auth/domain/repositories/login_repository.dart';
import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';
class LoginUseCase {
  
  LoginUseCase(this._repository);
  final LoginRepository _repository;
    Future<LoginEntity> call({required String mobile, required String pin}){
    return _repository.login(mobile: mobile, pin: pin);
  }
}