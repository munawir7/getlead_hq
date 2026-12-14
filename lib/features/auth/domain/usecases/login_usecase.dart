import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/core/error/app_exception.dart';
import 'package:getlead_hq/core/utils/validators.dart';
import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';
import 'package:getlead_hq/features/auth/domain/repositories/login_repository.dart';

/// Signs in with mobile number and PIN.
///
/// Rules: a mobile number with the right length for the chosen country
/// (10 digits for India; spaces around it are removed) and a 4-digit PIN;
/// anything else is refused before a request is sent.
class LoginUseCase {
  final LoginRepository _repository;

  const LoginUseCase(this._repository);

  Future<LoginEntity> call({
    CountryCode country = CountryCodes.india,
    required String mobile,
    required String pin,
  }) async {
    final error = Validators.mobile(mobile, country: country) ?? Validators.pin(pin);
    if (error != null) throw AppException(error);
    return _repository.login(country: country, mobile: mobile.trim(), pin: pin);
  }
}
