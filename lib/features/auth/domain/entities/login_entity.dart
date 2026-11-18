
class StaffEntity {
  final int id;
  final String name;
  final String role;

  const StaffEntity ({
    required this.id,
    required this.name,
    required this.role,

  });
}

  class LoginEntity {
    final String token;
    final StaffEntity staff;

     LoginEntity({
      required this.token, required this.staff
    });
  }
