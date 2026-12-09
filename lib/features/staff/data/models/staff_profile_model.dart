import 'package:getlead_hq/features/staff/domain/entities/staff_profile_entity.dart';

/// `GET /api/profile` -> `{"ok": true, "profile": {"id", "name", "mobile",
/// "role", "employee": {"employee_code", "full_name", "designation",
/// "job_title", "department", "join_date", "date_of_birth", "gender",
/// "email", "mobile_number", "city", "state", ...}}}`.
class StaffProfileModel extends StaffProfileEntity {
  const StaffProfileModel({
    required super.name,
    required super.designation,
    required super.employeeId,
    required super.department,
    required super.joinedDate,
    required super.email,
    required super.phone,
    required super.dateOfBirth,
    required super.gender,
  });

  factory StaffProfileModel.fromJson(Map<String, dynamic> body) {
    final profile = body['profile'] is Map<String, dynamic>
        ? body['profile'] as Map<String, dynamic>
        : body;
    final employee = profile['employee'] is Map<String, dynamic>
        ? profile['employee'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return StaffProfileModel(
      name: _text(employee['full_name']) ?? _text(profile['name']) ?? '',
      designation:
          _text(employee['designation']) ??
          _text(employee['job_title']) ??
          _text(profile['role']) ??
          '',
      employeeId: _text(employee['employee_code']) ?? '',
      department: _text(employee['department']) ?? '',
      joinedDate: _date(employee['join_date']),
      email: _text(employee['email']) ?? '',
      phone: _text(employee['mobile_number']) ?? _text(profile['mobile']) ?? '',
      dateOfBirth: _date(employee['date_of_birth']),
      gender: _text(employee['gender']) ?? '',
    );
  }

  static String? _text(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static DateTime? _date(Object? value) {
    final parsed = DateTime.tryParse(_text(value) ?? '');
    return parsed == null ? null : DateTime(parsed.year, parsed.month, parsed.day);
  }
}
