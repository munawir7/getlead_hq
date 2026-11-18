import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';

abstract class LoginRepository {
  Future<LoginEntity> login({required String mobile, required String pin});
}
