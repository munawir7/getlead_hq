import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';

class StaffModel extends StaffEntity {
  const StaffModel({
    required super.id,
    required super.name,
    required super.role,
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['id'] as int,
      name: json['name'] as String,
      role: json['role'] as String,
    );
  }
}

class LoginModel extends LoginEntity {
  LoginModel({required super.token, required StaffModel staff}) : super(staff: staff);

  /// Throws (turned into a safe message by safeApiCall) when the reply has
  /// no usable token, so a broken reply never counts as a login.
  factory LoginModel.fromJson(Map<String, dynamic> json) {
    final token = (json['token'] as String).trim();
    if (token.isEmpty) throw const FormatException('Empty token');
    return LoginModel(
      token: token,
      staff: StaffModel.fromJson(json['staff'] as Map<String, dynamic>),
    );
  }
}
