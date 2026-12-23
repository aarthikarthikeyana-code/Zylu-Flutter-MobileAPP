import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zylu_employee_management/models/employee.dart';
import 'package:zylu_employee_management/services/employee_api_service.dart';
import 'package:zylu_employee_management/state/employee_store.dart';

void main() {
  group('Employee Laravel JSON & backend eligibility mapping', () {
    test('Uses backend is_eligible_for_green_highlight without local recalc', () {
      final eligibleEmp = Employee.fromJson(<String, dynamic>{
        'id': 1,
        'employee_code': 'EMP001',
        'full_name': 'Aarthi Karthikeyan',
        'email': 'aarthi@zylu.com',
        'phone': '+91 9876543210',
        'designation': 'Flutter Developer',
        'department': 'Mobile Development',
        'joining_date': '2020-01-15',
        'employment_status': 'Active',
        'experience_years': 6,
        'experience_display': '6 Years',
        'is_eligible_for_green_highlight': true,
      });

      expect(eligibleEmp.dbId, 1);
      expect(eligibleEmp.id, 'EMP001');
      expect(eligibleEmp.isActive, isTrue);
      expect(eligibleEmp.experienceDisplay, '6 Years');
      expect(eligibleEmp.isEligibleForGreenHighlight(), isTrue);

      final notEligibleEmp = Employee.fromJson(<String, dynamic>{
        'id': 2,
        'employee_code': 'EMP004',
        'full_name': 'Suresh Babu',
        'email': 'suresh@zylu.com',
        'phone': '+91 9841223344',
        'designation': 'QA Lead',
        'department': 'QA',
        'joining_date': '2021-12-22',
        'employment_status': 'Active',
        'experience_years': 5,
        'experience_display': '5 Years',
        'is_eligible_for_green_highlight': false,
      });

      expect(notEligibleEmp.isEligibleForGreenHighlight(), isFalse);
    });

    test('Offline calendar-year calculation handles >5, ==5, <5, and Inactive', () {
      final ref = DateTime(2026, 12, 22);

      final activeSix = Employee(
        id: 'EMP101',
        name: 'Active Six',
        email: 'six@zylu.com',
        phone: '+91 9000000001',
        designation: 'Engineer',
        department: 'IT',
        joiningDate: DateTime(2020, 12, 22),
        isActive: true,
      );
      expect(activeSix.yearsOfService(ref), 6);
      expect(activeSix.isEligibleForGreenHighlight(ref), isTrue);

      final activeFive = activeSix.copyWith(joiningDate: DateTime(2021, 12, 22));
      expect(activeFive.yearsOfService(ref), 5);
      expect(activeFive.isEligibleForGreenHighlight(ref), isFalse);

      final activeTwo = activeSix.copyWith(joiningDate: DateTime(2024, 6, 1));
      expect(activeTwo.yearsOfService(ref), 2);
      expect(activeTwo.isEligibleForGreenHighlight(ref), isFalse);

      final inactiveEight = activeSix.copyWith(
        joiningDate: DateTime(2018, 1, 1),
        isActive: false,
      );
      expect(inactiveEight.yearsOfService(ref), 8);
      expect(inactiveEight.isEligibleForGreenHighlight(ref), isFalse);

      // Leap-year boundary: joined 2020-02-29
      final leapEmp = activeSix.copyWith(joiningDate: DateTime(2020, 2, 29));
      expect(leapEmp.yearsOfService(DateTime(2026, 2, 28)), 5);
      expect(leapEmp.isEligibleForGreenHighlight(DateTime(2026, 2, 28)), isFalse);
      expect(leapEmp.yearsOfService(DateTime(2026, 3, 1)), 6);
      expect(leapEmp.isEligibleForGreenHighlight(DateTime(2026, 3, 1)), isTrue);
    });
  });

  group('EmployeeStore Laravel REST API integration', () {
    test('Loads dashboard, employees, search, filter, and CRUD via API', () async {
      final db = <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'employee_code': 'EMP001',
          'full_name': 'Aarthi Karthikeyan',
          'email': 'aarthi@zylu.com',
          'phone': '+91 9876543210',
          'designation': 'Flutter Developer',
          'department': 'Mobile Development',
          'joining_date': '2020-01-15',
          'employment_status': 'Active',
          'experience_years': 6,
          'experience_display': '6 Years',
          'is_eligible_for_green_highlight': true,
        },
        <String, dynamic>{
          'id': 2,
          'employee_code': 'EMP008',
          'full_name': 'Vikram Singh',
          'email': 'vikram@zylu.com',
          'phone': '+91 9811233445',
          'designation': 'DevOps Engineer',
          'department': 'Cloud',
          'joining_date': '2018-09-05',
          'employment_status': 'Inactive',
          'experience_years': 8,
          'experience_display': '8 Years',
          'is_eligible_for_green_highlight': false,
        },
      ];

      final mockClient = MockClient((request) async {
        final path = request.url.path;

        if (request.method == 'GET' && path.endsWith('/dashboard')) {
          final active = db.where((e) => e['employment_status'] == 'Active').length;
          final eligible = db
              .where((e) => e['is_eligible_for_green_highlight'] == true)
              .length;
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'total_employees': db.length,
                'active_employees': active,
                'inactive_employees': db.length - active,
                'eligible_employees': eligible,
              },
            }),
            200,
          );
        }

        if (request.method == 'GET' && path.endsWith('/employees')) {
          final search = request.url.queryParameters['search']?.toLowerCase();
          final status = request.url.queryParameters['status'];
          final eligible = request.url.queryParameters['eligible'];

          final filtered = db.where((e) {
            if (search != null && search.isNotEmpty) {
              final name = (e['full_name'] as String).toLowerCase();
              final code = (e['employee_code'] as String).toLowerCase();
              if (!name.contains(search) && !code.contains(search)) {
                return false;
              }
            }
            if (status != null && e['employment_status'] != status) {
              return false;
            }
            if (eligible == 'true' &&
                e['is_eligible_for_green_highlight'] != true) {
              return false;
            }
            return true;
          }).toList();

          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': filtered,
              'meta': <String, dynamic>{
                'current_page': 1,
                'per_page': 15,
                'total': filtered.length,
                'last_page': 1,
              },
            }),
            200,
          );
        }

        if (request.method == 'POST' && path.endsWith('/employees')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final created = <String, dynamic>{
            ...body,
            'id': 3,
            'experience_years': 2,
            'experience_display': '2 Years',
            'is_eligible_for_green_highlight': false,
          };
          db.insert(0, created);
          return http.Response(
            jsonEncode(<String, dynamic>{'success': true, 'data': created}),
            201,
          );
        }

        if (request.method == 'PUT' && path.contains('/employees/')) {
          final id = int.parse(path.split('/').last);
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final idx = db.indexWhere((e) => e['id'] == id);
          db[idx] = <String, dynamic>{...db[idx], ...body};
          return http.Response(
            jsonEncode(<String, dynamic>{'success': true, 'data': db[idx]}),
            200,
          );
        }

        if (request.method == 'DELETE' && path.contains('/employees/')) {
          final id = int.parse(path.split('/').last);
          db.removeWhere((e) => e['id'] == id);
          return http.Response(
            jsonEncode(<String, dynamic>{'success': true}),
            200,
          );
        }

        return http.Response('Not Found', 404);
      });

      final api = EmployeeApiService(
        client: mockClient,
        baseUrl: 'http://192.168.1.7:8000/api',
      );
      final store = EmployeeStore(apiService: api);

      await store.initialize();
      expect(store.totalCount, 2);
      expect(store.activeCount, 1);
      expect(store.inactiveCount, 1);
      expect(store.eligibleCount, 1);
      expect(store.allEmployees.length, 2);

      // Add
      await store.addEmployee(
        Employee(
          id: 'EMP011',
          name: 'Divya Krishnan',
          email: 'divya@zylu.com',
          phone: '+91 9998887776',
          designation: 'Flutter Developer',
          department: 'Mobile Development',
          joiningDate: DateTime(2024, 1, 10),
          isActive: true,
        ),
      );
      expect(store.totalCount, 3);

      // Update
      final divya = store.findById('EMP011')!;
      await store.updateEmployee(divya.copyWith(isActive: false));
      expect(store.findById('EMP011')!.isActive, isFalse);

      // Delete
      await store.deleteEmployee(store.findById('EMP011')!);
      expect(store.totalCount, 2);
    });

    test('Parses Laravel 422 validation errors into ApiException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'message': 'The email has already been taken.',
            'errors': <String, dynamic>{
              'email': <String>['The email has already been taken.'],
            },
          }),
          422,
        );
      });

      final api = EmployeeApiService(
        client: mockClient,
        baseUrl: 'http://192.168.1.7:8000/api',
      );

      expect(
        () => api.createEmployee(
          Employee(
            id: 'EMP099',
            name: 'Test',
            email: 'dup@zylu.com',
            phone: '+91 9000000000',
            designation: 'Engineer',
            department: 'IT',
            joiningDate: DateTime(2022, 1, 1),
            isActive: true,
          ),
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.fieldErrors['email'],
            'email error',
            'The email has already been taken.',
          ),
        ),
      );
    });

    test('Persists added and updated employees across app restarts in offline mode',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final failingClient = MockClient(
        (_) async => throw http.ClientException('Network unreachable'),
      );

      // Session 1: Add an employee in offline mode
      final store1 = EmployeeStore(
        apiService: EmployeeApiService(
          client: failingClient,
          baseUrl: 'http://192.168.1.7:8000/api',
        ),
      );
      await store1.initialize();
      final initialCount = store1.totalCount;

      await store1.addEmployee(
        Employee(
          id: 'EMP099',
          name: 'Persistent User',
          email: 'persist@zylu.com',
          phone: '+91 9876501234',
          designation: 'QA Lead',
          department: 'Quality',
          joiningDate: DateTime(2018, 1, 1),
          isActive: true,
        ),
      );
      expect(store1.totalCount, initialCount + 1);

      // Session 2: Brand new EmployeeStore simulating complete app close & reopen
      final store2 = EmployeeStore(
        apiService: EmployeeApiService(
          client: failingClient,
          baseUrl: 'http://192.168.1.7:8000/api',
        ),
      );
      await store2.initialize();

      expect(store2.totalCount, initialCount + 1);
      final restored = store2.findById('EMP099');
      expect(restored, isNotNull);
      expect(restored!.name, 'Persistent User');
      expect(store2.isNewlyAdded(restored), isTrue);
    });
  });
}
