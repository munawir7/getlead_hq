import 'package:getlead_hq/features/auth/domain/entities/login_entity.dart';

class StaffModel extends StaffEntity {
  const StaffModel({
    required super.id,
    required super.name,
    required super.role
  });

  factory StaffModel.fromJson(Map<String, dynamic>json) {
    return StaffModel(
      id: json['id'] as int, 
      name: json['name']as String, 
      role: json['role']as String);
  }
}

  class LoginModel extends LoginEntity {
     LoginModel({
      required super.token, required StaffModel staff
    })
    : super(staff: staff);

    factory LoginModel.fromJson(Map<String, dynamic> json){
      return LoginModel(
        token: json['token']as String, 
        staff: StaffModel.fromJson(json['staff'] as Map<String, dynamic>),
        );
    }
  }