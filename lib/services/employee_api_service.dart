import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../models/employee.dart';
import '../core/config/api_config.dart';

class ApiException implements Exception {
  ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const <String, String>{},
  });

  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}

class DashboardStats {
  const DashboardStats({
    required this.totalEmployees,
    required this.activeEmployees,
    required this.inactiveEmployees,
    required this.eligibleEmployees,
  });

  final int totalEmployees;
  final int activeEmployees;
  final int inactiveEmployees;
  final int eligibleEmployees;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalEmployees: (json['total_employees'] as num?)?.toInt() ?? 0,
      activeEmployees: (json['active_employees'] as num?)?.toInt() ?? 0,
      inactiveEmployees: (json['inactive_employees'] as num?)?.toInt() ?? 0,
      eligibleEmployees: (json['eligible_employees'] as num?)?.toInt() ?? 0,
    );
  }
}

class ReportSummary {
  const ReportSummary({
    required this.totalEmployees,
    required this.activeEmployees,
    required this.eligibleEmployees,
    required this.activeRatePercent,
    required this.departments,
  });

  final int totalEmployees;
  final int activeEmployees;
  final int eligibleEmployees;
  final int activeRatePercent;
  final Map<String, int> departments;

  factory ReportSummary.fromJson(Map<String, dynamic> json) {
    final deptMap = <String, int>{};
    final rawDepts = json['departments'] as List<dynamic>? ?? const <dynamic>[];
    for (final item in rawDepts) {
      if (item is Map<String, dynamic>) {
        final name = (item['department'] ?? '').toString();
        final count = (item['count'] as num?)?.toInt() ?? 0;
        if (name.isNotEmpty) {
          deptMap[name] = count;
        }
      }
    }
    return ReportSummary(
      totalEmployees: (json['total_employees'] as num?)?.toInt() ?? 0,
      activeEmployees: (json['active_employees'] as num?)?.toInt() ?? 0,
      eligibleEmployees: (json['eligible_employees'] as num?)?.toInt() ?? 0,
      activeRatePercent: (json['active_rate_percent'] as num?)?.toInt() ?? 0,
      departments: deptMap,
    );
  }
}

class AuthSession {
  const AuthSession({
    required this.token,
    required this.name,
    required this.email,
  });

  final String token;
  final String name;
  final String email;
}

class PaginatedEmployees {
  const PaginatedEmployees({
    required this.employees,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<Employee> employees;
  final int currentPage;
  final int lastPage;
  final int total;
}

/// REST client for the Zylu PHP Laravel API.
class EmployeeApiService {
  EmployeeApiService({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String baseUrl;
  String? _authToken;

  void setAuthToken(String? token) {
    _authToken = token;
  }

  String? get authToken => _authToken;

  Map<String, String> get _headers => <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_authToken != null && _authToken!.isNotEmpty)
          'Authorization': 'Bearer $_authToken',
      };

  Future<AuthSession> login(String email, String password) async {
    final uri = Uri.parse('$baseUrl/login');
    final decoded = await _send(
      () => _client.post(
        uri,
        headers: _headers,
        body: jsonEncode(<String, dynamic>{
          'email': email,
          'password': password,
        }),
      ),
    );
    final data = decoded['data'] as Map<String, dynamic>? ?? decoded;
    final user = data['user'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final token = (data['token'] ?? '').toString();
    _authToken = token;
    return AuthSession(
      token: token,
      name: (user['name'] ?? 'Zylu HR Admin').toString(),
      email: (user['email'] ?? email).toString(),
    );
  }

  Future<void> logout() async {
    try {
      final uri = Uri.parse('$baseUrl/logout');
      await _send(() => _client.post(uri, headers: _headers));
    } finally {
      _authToken = null;
    }
  }

  Future<ReportSummary> fetchReports() async {
    final uri = Uri.parse('$baseUrl/reports');
    final decoded = await _send(() => _client.get(uri, headers: _headers));
    final data = decoded['data'] as Map<String, dynamic>? ?? decoded;
    return ReportSummary.fromJson(data);
  }

  Future<DashboardStats> fetchDashboard() async {
    final uri = Uri.parse('$baseUrl/dashboard');
    final decoded = await _send(() => _client.get(uri, headers: _headers));
    final data = decoded['data'] as Map<String, dynamic>? ?? decoded;
    return DashboardStats.fromJson(data);
  }

  Future<PaginatedEmployees> fetchEmployees({
    String? search,
    String? status,
    bool? eligible,
    int page = 1,
    int perPage = 15,
  }) async {
    final params = <String, String>{
      'page': '$page',
      'per_page': '$perPage',
    };
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (status != null && status.isNotEmpty) {
      params['status'] = status;
    }
    if (eligible == true) {
      params['eligible'] = 'true';
    }

    final uri = Uri.parse('$baseUrl/employees').replace(queryParameters: params);
    final decoded = await _send(() => _client.get(uri, headers: _headers));

    final rawList = decoded['data'] as List<dynamic>? ?? const <dynamic>[];
    final employees = rawList
        .whereType<Map<String, dynamic>>()
        .map(Employee.fromJson)
        .toList();

    final meta = decoded['meta'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return PaginatedEmployees(
      employees: employees,
      currentPage: (meta['current_page'] as num?)?.toInt() ?? page,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? page,
      total: (meta['total'] as num?)?.toInt() ?? employees.length,
    );
  }

  Future<Employee> fetchEmployee(int id) async {
    final uri = Uri.parse('$baseUrl/employees/$id');
    final decoded = await _send(() => _client.get(uri, headers: _headers));
    final data = decoded['data'] as Map<String, dynamic>? ?? decoded;
    return Employee.fromJson(data);
  }

  Future<Employee> createEmployee(Employee employee) async {
    final uri = Uri.parse('$baseUrl/employees');
    final decoded = await _send(
      () => _client.post(
        uri,
        headers: _headers,
        body: jsonEncode(employee.toJson()),
      ),
    );
    final data = decoded['data'] as Map<String, dynamic>? ?? decoded;
    return Employee.fromJson(data);
  }

  Future<Employee> updateEmployee(Employee employee) async {
    final targetId = employee.dbId ?? employee.id;
    final uri = Uri.parse('$baseUrl/employees/$targetId');
    final decoded = await _send(
      () => _client.put(
        uri,
        headers: _headers,
        body: jsonEncode(employee.toJson()),
      ),
    );
    final data = decoded['data'] as Map<String, dynamic>? ?? decoded;
    return Employee.fromJson(data);
  }

  Future<void> deleteEmployee(int id) async {
    final uri = Uri.parse('$baseUrl/employees/$id');
    await _send(() => _client.delete(uri, headers: _headers));
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      final response = await requestFn().timeout(ApiConfig.requestTimeout);

      Map<String, dynamic> decoded = <String, dynamic>{};
      if (response.body.isNotEmpty) {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        } else {
          throw ApiException('Invalid API response format.');
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      final errorsMap = <String, String>{};
      final rawErrors = decoded['errors'];
      if (rawErrors is Map<String, dynamic>) {
        rawErrors.forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            errorsMap[key] = value.first.toString();
          } else if (value != null) {
            errorsMap[key] = value.toString();
          }
        });
      }

      final message = (decoded['message'] ??
              'Request failed with status ${response.statusCode}')
          .toString();
      throw ApiException(
        message,
        statusCode: response.statusCode,
        fieldErrors: errorsMap,
      );
    } on ApiException {
      rethrow;
    } on SocketException {
      throw ApiException(
        'Cannot reach Laravel server at $baseUrl. Check Wi-Fi and server status.',
      );
    } on TimeoutException {
      throw ApiException('Request timed out while connecting to $baseUrl.');
    } on FormatException {
      throw ApiException('Invalid JSON response received from server.');
    } catch (e) {
      throw ApiException('Unexpected network error: $e');
    }
  }
}
