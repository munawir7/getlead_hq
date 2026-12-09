import 'package:getlead_hq/features/staff/domain/entities/staff_profile_entity.dart';
import 'package:getlead_hq/features/staff/domain/repositories/staff_repository.dart';

class GetMyProfileUseCase {
  final StaffRepository repository;

  const GetMyProfileUseCase(this.repository);

  Future<StaffProfileEntity> call() => repository.getMyProfile();
}
