import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zylu_employee_management/core/theme/zylu_theme.dart';
import 'package:zylu_employee_management/core/utils/country_phone.dart';
import 'package:zylu_employee_management/models/employee.dart';
import 'package:zylu_employee_management/screens/add_employee_screen.dart';
import 'package:zylu_employee_management/screens/employee_details_screen.dart';
import 'package:zylu_employee_management/screens/login_screen.dart';
import 'package:zylu_employee_management/screens/main_shell.dart';
import 'package:zylu_employee_management/screens/splash_screen.dart';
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
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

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

    // Profile tab & Logout confirmation popup
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Zylu HR Admin'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Logout'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    // Confirmation popup appears; Cancel keeps user logged in
    expect(
      find.text('Are you sure you want to log out of Zylu Admin?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(loggedOut, isFalse);

    // Confirm Logout triggers onLogout
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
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

    // Invalid email & short phone for India (+91)
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter email address'),
      'invalid-email',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. 9876543210'),
      '12345',
    );
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(
      find.text('Enter a valid 10-digit mobile number for India (+91)'),
      findsOneWidget,
    );

    // Invalid 10-digit starting digit for India (+91)
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. 9876543210'),
      '1234567890',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('India mobile number must start with 6, 7, 8, or 9'),
      findsOneWidget,
    );

    // >10 digits for India (+91) is rejected by validator and truncated by formatter
    expect(
      CountryPhoneData.india.validateLocalNumber('987654321099'),
      'Enter a valid 10-digit mobile number for India (+91)',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. 9876543210'),
      '9876543210',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('India mobile number must start with 6, 7, 8, or 9'),
      findsNothing,
    );

    // Open searchable country picker, select UAE (+971), validate 9-digit rule
    await tester.tap(find.text('+91'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Search country or dial code...'),
      'Emirates',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('United Arab Emirates'));
    await tester.pumpAndSettle();
    expect(find.text('+971'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. 501234567'),
      '50123456',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid 9-digit mobile number for United Arab Emirates (+971)'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. 501234567'),
      '501234567',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid 9-digit mobile number for United Arab Emirates (+971)'),
      findsNothing,
    );
  });

  testWidgets('Edit Employee parses existing E.164 phone and country code',
      (tester) async {
    final store = _createMockStore();
    await store.initialize();

    final uaeEmp = Employee(
      dbId: 10,
      id: 'EMP099',
      name: 'Nadia Ali',
      email: 'nadia@zylu.com',
      phone: '+971501234567',
      designation: 'Product Manager',
      department: 'Product',
      joiningDate: DateTime(2022, 1, 10),
      isActive: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ZyluTheme.lightTheme,
        home: AddEmployeeScreen(
          store: store,
          existingEmployee: uaeEmp,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('+971'), findsOneWidget);
    expect(find.text('501234567'), findsOneWidget);
    expect(CountryPhoneData.parse('+91 9876543210').localDigits, '9876543210');
  });

  testWidgets('SplashScreen animates and triggers onFinished exactly once',
      (tester) async {
    var finishCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: ZyluTheme.lightTheme,
        home: SplashScreen(onFinished: () => finishCount++),
      ),
    );

    expect(find.text('Employee'), findsOneWidget);
    expect(find.text('Management'), findsOneWidget);
    expect(find.text('Smart People. Stronger Team.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 5900));
    expect(finishCount, 1);

    // Extra tap after completion must not trigger duplicate navigation
    await tester.tap(find.byType(SplashScreen));
    await tester.pump();
    expect(finishCount, 1);
  });

  testWidgets('Mobile back button navigates through previous tab history',
      (tester) async {
    final store = _createMockStore();
    await store.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: ZyluTheme.lightTheme,
        home: MainShell(store: store),
      ),
    );
    await tester.pumpAndSettle();

    int currentTab() =>
        tester.widget<IndexedStack>(find.byType(IndexedStack)).index ?? -1;

    // Navigate: Home (0) -> Employees (1) -> Reports (2) -> Profile (3)
    await tester.tap(find.text('Employees'));
    await tester.pumpAndSettle();
    expect(currentTab(), 1);

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(currentTab(), 2);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(currentTab(), 3);

    // System back: Profile (3) -> Reports (2)
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(currentTab(), 2);

    // System back: Reports (2) -> Employees (1)
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(currentTab(), 1);

    // System back: Employees (1) -> Dashboard (0)
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(currentTab(), 0);
  });
}
