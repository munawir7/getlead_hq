import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getlead_hq/core/storage/token_storage.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_api_datasource.dart';
import 'package:getlead_hq/features/staff/data/datasources/staff_sample_datasource.dart';
import 'package:getlead_hq/features/staff/data/models/staff_profile_model.dart';

/// Shape of the real `GET /api/profile` reply (1 Dec), all values made up.
const _reply = {
  'ok': true,
  'profile': {
    'id': 99,
    'name': 'Test',
    'mobile': '9000000001',
    'role': 'developer',
    'employee': {
      'employee_code': 'GL999',
      'full_name': 'TEST PERSON',
      'profile_image_url': null,
      'job_title': 'Developer',
      'department': 'Development',
      'designation': 'Senior Developer',
      'join_date': '2020-01-15',
      'date_of_birth': '1990-05-20',
      'gender': 'Female',
      'email': null,
      'mobile_number': '9000000002',
      'alternative_number_1': '9000000003',
      'alternative_number_2': null,
      'address': 'Test House, Test Road',
      'city': 'Test City',
      'state': 'Kerala',
      'country': 'INDIA',
      'emergency_contact_name': 'TEST CONTACT',
      'emergency_contact_number': '9000000004',
      'relationship': 'SPOUSE',
    },
  },
};

void main() {
  test('reads the employee fields', () {
    final p = StaffProfileModel.fromJson(_reply);

    expect(p.name, 'TEST PERSON'); // full_name wins over the short name
    expect(p.designation, 'Senior Developer');
    expect(p.employeeId, 'GL999');
    expect(p.department, 'Development');
    expect(p.joinedDate, DateTime(2020, 1, 15));
    expect(p.dateOfBirth, DateTime(1990, 5, 20));
    expect(p.gender, 'Female');
    expect(p.phone, '9000000002');
    expect(p.email, ''); // null -> "Not available" on screen
  });

  test('home city is not used as the work location; missing fields are empty', () {
    final p = StaffProfileModel.fromJson(_reply);
    expect(p.location, '');
    expect(p.workLocation, '');
    expect(p.maritalStatus, '');
  });

  test('without an employee record: login name, role and mobile', () {
    final p = StaffProfileModel.fromJson({
      'ok': true,
      'profile': {'id': 1, 'name': 'Short Name', 'mobile': '9000000005', 'role': 'developer'},
    });
    expect(p.name, 'Short Name');
    expect(p.designation, 'developer');
    expect(p.phone, '9000000005');
    expect(p.employeeId, '');
    expect(p.joinedDate, isNull);
  });

  test('GET /profile', () async {
    final requests = <RequestOptions>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      requests.add(options);
      handler.resolve(Response(requestOptions: options, statusCode: 200, data: _reply));
    }));
    const storage = TokenStorage(FlutterSecureStorage());

    final profile = await StaffApiDatasource(dio, fallback: StaffSampleDatasource(storage)).getMyProfile();

    expect(requests.single.path, '/profile');
    expect(profile.employeeId, 'GL999');
  });
}
