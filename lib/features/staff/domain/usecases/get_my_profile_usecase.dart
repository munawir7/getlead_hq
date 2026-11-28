import '../entities/staff_profile_entity.dart';
import '../repositories/staff_repository.dart';

class GetMyProfileUseCase {
  final StaffRepository repository;

  const GetMyProfileUseCase(this.repository);

  Future<StaffProfileEntity> call() => repository.getMyProfile();
}
