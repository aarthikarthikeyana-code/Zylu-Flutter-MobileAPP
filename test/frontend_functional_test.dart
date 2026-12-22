import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zylu_employee_management/core/theme/zylu_theme.dart';
import 'package:zylu_employee_management/screens/add_employee_screen.dart';
import 'package:zylu_employee_management/screens/employee_details_screen.dart';
import 'package:zylu_employee_management/screens/login_screen.dart';
import 'package:zylu_employee_management/screens/main_shell.dart';
import 'package:zylu_employee_management/services/employee_api_service.dart';
import 'package:zylu_employee_management/state/employee_store.dart';

EmployeeStore _createMockStore() {
  final db = <Map<String, dynamic>>[
    {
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
    {
      'id': 2,
      'employee_code': 'EMP004',
      'full_name': 'Suresh Babu',
      'email': 'suresh@zylu.com',
      'phone': '+91 9841223344',
      'designation': 'QA Engineer',
      'department': 'QA',
      'joining_date': '2021-12-22',
      'employment_status': 'Active',
      'experience_years': 5,
      'experience_display': '5 Years',
      'is_eligible_for_green_highlight': false,
    },
    {
      'id': 3,
      'employee_code': 'EMP005',
      'full_name': 'Rahul Sharma',
      'email': 'rahul@zylu.com',
      'phone': '+91 9845011223',
      'designation': 'UI/UX Designer',
      'department': 'Design',
      'joining_date': '2024-02-12',
      'employment_status': 'Active',
      'experience_years': 2,
      'experience_display': '2 Years',
      'is_eligible_for_green_highlight': false,
    },
    {
      'id': 4,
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
      final eligible =
          db.where((e) => e['is_eligible_for_green_highlight'] == true).length;
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {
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
          if (!name.contains(search) && !code.contains(search)) return false;
        }
        if (status != null && e['employment_status'] != status) return false;
        if (eligible == 'true' && e['is_eligible_for_green_highlight'] != true) {
          return false;
        }
        return true;
      }).toList();

      return http.Response(
        jsonEncode({
          'success': true,
          'data': filtered,
          'meta': {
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
      final created = {
        ...body,
        'id': 99,
        'experience_years': 1,
        'experience_display': '1 Year',
        'is_eligible_for_green_highlight': false,
      };
      db.insert(0, created);
      return http.Response(jsonEncode({'success': true, 'data': created}), 201);
    }

    if (request.method == 'PUT' && path.contains('/employees/')) {
      final id = int.parse(path.split('/').last);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final idx = db.indexWhere((e) => e['id'] == id);
      db[idx] = {...db[idx], ...body};
      return http.Response(jsonEncode({'success': true, 'data': db[idx]}), 200);
    }

    if (request.method == 'DELETE' && path.contains('/employees/')) {
      final id = int.parse(path.split('/').last);
      db.removeWhere((e) => e['id'] == id);
      return http.Response(jsonEncode({'success': true}), 200);
    }

    return http.Response('Not Found', 404);
  });

  return EmployeeStore(
    apiService: EmployeeApiService(
      client: mockClient,
      baseUrl: 'http://192.168.1.7:8000/api',
    ),
  );
}

void main() {
  testWidgets('Login Screen validates credentials and signs in manually',
      (tester) async {
    var loggedIn = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ZyluTheme.lightTheme,
        home: LoginScreen(onLoginSuccess: () => loggedIn = true),
      ),
    );

    // Invalid login
    await tester.enterText(
      find.byType(TextFormField).first,
      'wrong@zylu.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'badpass');
    await tester.tap(find.text('Sign In'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Invalid admin email or password.'), findsOneWidget);
    expect(loggedIn, isFalse);

    // Manual valid Sign In (no Auto-Fill card)
    expect(find.text('Auto-Fill'), findsNothing);
    await tester.enterText(
      find.byType(TextFormField).first,
      'admin@zylu.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'zylu@2026');
    await tester.tap(find.text('Sign In'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(loggedIn, isTrue);
  });

  testWidgets('Dashboard, Directory, Search, Filters, Green Rule, Reports & Profile',
      (tester) async {
    final store = _createMockStore();
    await store.initialize();

    var loggedOut = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ZyluTheme.lightTheme,
        home: MainShell(
          store: store,
          onLogout: () => loggedOut = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Dashboard stats
    expect(find.text('Total Employees'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('3'), findsAtLeastNWidgets(1)); // Active + notification badge
    expect(find.text('Zylu HQ'), findsOneWidget);

    // Navigate to Directory via Employees tab
    await tester.tap(find.text('Employees'));
    await tester.pumpAndSettle();

    expect(find.text('Aarthi Karthikeyan'), findsAtLeastNWidgets(1));
    expect(find.text('5+ Years • Active'), findsOneWidget); // Only Aarthi

    // Filter Inactive
    await tester.tap(find.text('Inactive'));
    await tester.pumpAndSettle();
    expect(find.text('Vikram Singh'), findsOneWidget);
    expect(find.text('5+ Years • Active'), findsNothing);

    // Filter All & Search by code
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'EMP004');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(find.text('Suresh Babu'), findsOneWidget);

    // Clear search
    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    // Reports tab
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Workforce Reports'), findsOneWidget);
    expect(find.text('1 Eligible Employees'), findsOneWidget);

    // Profile tab & Logout
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Zylu HR Admin'), findsOneWidget);
    await tester.ensureVisible(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pump();
    expect(loggedOut, isTrue);
  });

  testWidgets('Employee Details, Edit, Add validation, and Delete confirmation',
      (tester) async {
    final store = _createMockStore();
    await store.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: ZyluTheme.lightTheme,
        home: EmployeeDetailsScreen(
          employeeId: 'EMP001',
          store: store,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Details & Green banner
    expect(find.text('Aarthi Karthikeyan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Eligible for Green Highlight'),
      200,
    );
    expect(find.text('6 Years'), findsOneWidget);
    expect(find.text('Eligible for Green Highlight'), findsOneWidget);

    // Delete confirmation -> Cancel preserves employee
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Employee'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.totalCount, 4);

    // Delete confirmation -> Confirm removes employee
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete').last);
    await tester.pumpAndSettle();
    expect(store.totalCount, 3);
  });

  testWidgets('Add Employee form validates empty & invalid fields',
      (tester) async {
    final store = _createMockStore();
    await store.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: ZyluTheme.lightTheme,
        home: AddEmployeeScreen(store: store),
      ),
    );
    await tester.pumpAndSettle();

    // Submit empty
    await tester.tap(find.text('Save Employee'));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Phone number is required'), findsOneWidget);

    // Invalid email & short phone
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter email address'),
      'invalid-email',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. +91 9876543210'),
      '12345',
    );
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);

    // Invalid 10-digit starting digit
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. +91 9876543210'),
      '1234567890',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Mobile number must start with 6, 7, 8, or 9'),
      findsOneWidget,
    );

    // Valid +91 mobile clears phone error
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. +91 9876543210'),
      '+91 9876543210',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Mobile number must start with 6, 7, 8, or 9'),
      findsNothing,
    );
    expect(find.text('Enter a valid 10-digit mobile number'), findsNothing);
  });
}
