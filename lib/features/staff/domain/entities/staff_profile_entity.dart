class StaffProfileEntity {
  final String name;
  final String designation;
  final String employeeId;
  final String department;
  final DateTime? joinedDate;
  final String email;
  final String phone;
  final DateTime? dateOfBirth;
  final String gender;

  const StaffProfileEntity({
    required this.name,
    required this.designation,
    required this.employeeId,
    required this.department,
    required this.joinedDate,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.gender,
  });
}
