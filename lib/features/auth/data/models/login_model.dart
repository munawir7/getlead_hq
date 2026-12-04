import 'package:getlead_hq/core/utils/json_helper.dart';
import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';

class StaffModel extends StaffEntity {
  const StaffModel({
    required super.id,
    required super.name,
    required super.role,
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      // Tolerant: an id sent as text, or a missing name / role, must not
      // turn a correct PIN into a failed login.
      id: jsonInt(json['id']) ?? 0,
      name: jsonText(json['name']).trim(),
      role: jsonText(json['role']).trim(),
    );
  }
}

class LoginModel extends LoginEntity {
  LoginModel({required super.token, required StaffModel staff}) : super(staff: staff);

  /// Throws (turned into a safe message by safeApiCall) when the reply has
  /// no usable token, so a broken reply never counts as a login.
  factory LoginModel.fromJson(Map<String, dynamic> json) {
    final token = jsonText(json['token']).trim();
    if (token.isEmpty) throw const FormatException('Empty token');
    final staff = json['staff'];
    return LoginModel(
      token: token,
      staff: StaffModel.fromJson(staff is Map ? Map<String, dynamic>.from(staff) : const {}),
    );
  }
}
