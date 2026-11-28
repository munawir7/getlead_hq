class StaffProfileEntity {
  final String name;
  final String designation;
  final String employeeId;
  final String department;
  final String location;
  final DateTime? joinedDate;
  final String email;
  final String phone;
  final DateTime? dateOfBirth;
  final String gender;
  final String maritalStatus;
  final String workLocation;

  const StaffProfileEntity({
    required this.name,
    required this.designation,
    required this.employeeId,
    required this.department,
    required this.location,
    required this.joinedDate,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.gender,
    required this.maritalStatus,
    required this.workLocation,
  });
}
