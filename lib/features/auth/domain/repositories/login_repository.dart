import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';

abstract class LoginRepository {
  Future<LoginEntity> login({
    required CountryCode country,
    required String mobile,
    required String pin,
  });

  /// True when a login token is saved on the phone.
  Future<bool> hasSession();

  /// Ends the session on the server (best effort) and always clears it locally.
  Future<void> logout();
}
