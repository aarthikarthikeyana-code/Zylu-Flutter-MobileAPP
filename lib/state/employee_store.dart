import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/api_config.dart';
import '../models/employee.dart';
import '../services/employee_api_service.dart';

enum EmployeeFilter { all, active, inactive, eligible }

/// Central state store backed by the Zylu Laravel REST API with offline fallback.
class EmployeeStore extends ChangeNotifier {
  EmployeeStore({
    EmployeeApiService? apiService,
  }) : _apiService = apiService ?? EmployeeApiService();

  static const String _offlineStorageKey = 'zylu_offline_employees_v1';
  static const String _newlyAddedStorageKey = 'zylu_newly_added_ids_v1';

  final EmployeeApiService _apiService;
  final List<Employee> _employees = <Employee>[];
  final List<Employee> _offlineDb = List<Employee>.from(_fallbackEmployees);
  final Set<String> _newlyAddedIds = <String>{};
  bool _offlineDbLoaded = false;

  DashboardStats _stats = const DashboardStats(
    totalEmployees: 0,
    activeEmployees: 0,
    inactiveEmployees: 0,
    eligibleEmployees: 0,
  );

  EmployeeFilter _activeFilter = EmployeeFilter.all;
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isOfflineMode = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _lastPage = 1;
  String _adminName = 'Zylu HR Admin';
  String _adminEmail = 'admin@zylu.com';
  Map<String, int> _departmentCounts = const <String, int>{};

  String get adminName => _adminName;
  String get adminEmail => _adminEmail;
  Map<String, int> get departmentCounts {
    if (_departmentCounts.isNotEmpty) {
      return _departmentCounts;
    }
    final map = <String, int>{};
    final source = _isOfflineMode ? _offlineDb : _employees;
    for (final emp in source) {
      map[emp.department] = (map[emp.department] ?? 0) + 1;
    }
    return map;
  }

  List<Employee> get allEmployees => List<Employee>.unmodifiable(_employees);
  List<Employee> get filteredEmployees =>
      List<Employee>.unmodifiable(_employees);
  List<Employee> get recentEmployees => _employees.take(3).toList();

  EmployeeFilter get activeFilter => _activeFilter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isOfflineMode => _isOfflineMode;
  String? get errorMessage => _errorMessage;
  bool get hasMorePages => _currentPage < _lastPage;
  bool isNewlyAdded(Employee employee) =>
      _newlyAddedIds.contains(employee.id.toUpperCase());

  int get totalCount => _stats.totalEmployees;
  int get activeCount => _stats.activeEmployees;
  int get inactiveCount => _stats.inactiveEmployees;
  int get eligibleCount => _stats.eligibleEmployees;

  Future<void> login(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    try {
      final session = await _apiService.login(normalized, password);
      _adminName = session.name;
      _adminEmail = session.email;
      _isOfflineMode = false;
      await refreshAll();
    } on ApiException catch (e) {
      if (_isConnectionFailure(e)) {
        if (ApiConfig.allowOfflineDemoAuth &&
            normalized == 'admin@zylu.com' &&
            password == 'zylu@2026') {
          _adminName = 'Zylu HR Admin';
          _adminEmail = 'admin@zylu.com';
          await _loadOfflineDb();
          _syncFromOfflineFallback();
          notifyListeners();
          return;
        }
        if (!ApiConfig.allowOfflineDemoAuth) {
          throw ApiException(
            'Unable to reach Zylu server. Please check your connection.',
          );
        }
        throw ApiException('Invalid admin email or password.', statusCode: 401);
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (_) {
      _apiService.setAuthToken(null);
    }
  }

  Future<void> initialize() async {
    await _loadOfflineDb();
    if (ApiConfig.isStandaloneDemo) {
      _syncFromOfflineFallback();
      notifyListeners();
      return;
    }
    await refreshAll();
  }

  Future<void> refreshAll() async {
    await _loadOfflineDb();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        _apiService.fetchDashboard(),
        _fetchFilteredPage(page: 1),
      ]);
      _stats = results[0] as DashboardStats;
      final pageData = results[1] as PaginatedEmployees;
      _employees
        ..clear()
        ..addAll(pageData.employees);
      _currentPage = pageData.currentPage;
      _lastPage = pageData.lastPage;
      _isOfflineMode = false;
      try {
        final report = await _apiService.fetchReports();
        _departmentCounts = report.departments;
      } catch (_) {}
    } on ApiException catch (e) {
      if (_isConnectionFailure(e)) {
        _syncFromOfflineFallback();
      } else {
        _errorMessage = e.message;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDirectory({bool resetPage = true}) async {
    if (_isOfflineMode) {
      _syncFromOfflineFallback();
      notifyListeners();
      return;
    }

    if (resetPage) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final pageData = await _fetchFilteredPage(page: 1);
      _employees
        ..clear()
        ..addAll(pageData.employees);
      _currentPage = pageData.currentPage;
      _lastPage = pageData.lastPage;
    } on ApiException catch (e) {
      if (_isConnectionFailure(e)) {
        _syncFromOfflineFallback();
      } else {
        _errorMessage = e.message;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreEmployees() async {
    if (_isOfflineMode || _isLoadingMore || !hasMorePages) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final pageData = await _fetchFilteredPage(page: _currentPage + 1);
      _employees.addAll(pageData.employees);
      _currentPage = pageData.currentPage;
      _lastPage = pageData.lastPage;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<PaginatedEmployees> _fetchFilteredPage({required int page}) {
    final String? status = switch (_activeFilter) {
      EmployeeFilter.active => 'Active',
      EmployeeFilter.inactive => 'Inactive',
      _ => null,
    };
    final bool? eligible =
        _activeFilter == EmployeeFilter.eligible ? true : null;

    return _apiService.fetchEmployees(
      search: _searchQuery,
      status: status,
      eligible: eligible,
      page: page,
    );
  }

  void setFilter(EmployeeFilter filter) {
    if (_activeFilter == filter) return;
    _activeFilter = filter;
    fetchDirectory();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    fetchDirectory();
  }

  Future<Employee> fetchEmployeeDetails(int id) async {
    if (_isOfflineMode) {
      return _offlineDb.firstWhere((e) => e.dbId == id);
    }
    final fresh = await _apiService.fetchEmployee(id);
    final idx = _employees.indexWhere((e) => e.dbId == fresh.dbId);
    if (idx != -1) {
      _employees[idx] = fresh;
      notifyListeners();
    }
    return fresh;
  }

  Future<Employee> addEmployee(Employee employee) async {
    if (_isOfflineMode) {
      return _addOfflineEmployee(employee);
    }
    try {
      final created = await _apiService.createEmployee(employee);
      _newlyAddedIds.add(created.id.toUpperCase());
      await _saveOfflineDb();
      await refreshAll();
      return created;
    } on ApiException catch (e) {
      if (_isConnectionFailure(e)) {
        return _addOfflineEmployee(employee);
      }
      rethrow;
    }
  }

  Future<Employee> updateEmployee(Employee updated) async {
    if (_isOfflineMode) {
      return _updateOfflineEmployee(updated);
    }
    try {
      final saved = await _apiService.updateEmployee(updated);
      await refreshAll();
      return saved;
    } on ApiException catch (e) {
      if (_isConnectionFailure(e)) {
        return _updateOfflineEmployee(updated);
      }
      rethrow;
    }
  }

  Future<void> deleteEmployee(Employee employee) async {
    if (_isOfflineMode) {
      await _deleteOfflineEmployee(employee);
      return;
    }
    final targetId = employee.dbId;
    if (targetId == null) {
      throw ApiException('Missing database ID for employee.');
    }
    try {
      await _apiService.deleteEmployee(targetId);
      _newlyAddedIds.remove(employee.id.toUpperCase());
      await _saveOfflineDb();
      await refreshAll();
    } on ApiException catch (e) {
      if (_isConnectionFailure(e)) {
        await _deleteOfflineEmployee(employee);
        return;
      }
      rethrow;
    }
  }

  Future<void> toggleEmployeeStatus(Employee employee) async {
    final toggled = Employee(
      dbId: employee.dbId,
      id: employee.id,
      name: employee.name,
      email: employee.email,
      phone: employee.phone,
      designation: employee.designation,
      department: employee.department,
      location: employee.location,
      joiningDate: employee.joiningDate,
      isActive: !employee.isActive,
      profileImage: employee.profileImage,
      avatarVariant: employee.avatarVariant,
    );
    await updateEmployee(toggled);
  }

  String generateNextId() {
    final source = _isOfflineMode ? _offlineDb : _employees;
    int maxNumber = 0;
    for (final emp in source) {
      final match = RegExp(r'EMP(\d+)').firstMatch(emp.id);
      if (match != null) {
        final numVal = int.tryParse(match.group(1) ?? '') ?? 0;
        if (numVal > maxNumber) maxNumber = numVal;
      }
    }
    return 'EMP${(maxNumber + 1).toString().padLeft(3, '0')}';
  }

  Employee? findById(String idOrCode) {
    for (final emp in _employees) {
      if (emp.id == idOrCode || '${emp.dbId}' == idOrCode) return emp;
    }
    return null;
  }

  bool _isConnectionFailure(ApiException e) => e.statusCode == null;

  void _syncFromOfflineFallback() {
    _isOfflineMode = true;
    _errorMessage = null;

    final active = _offlineDb.where((e) => e.isActive).length;
    final eligible =
        _offlineDb.where((e) => e.isEligibleForGreenHighlight()).length;

    _stats = DashboardStats(
      totalEmployees: _offlineDb.length,
      activeEmployees: active,
      inactiveEmployees: _offlineDb.length - active,
      eligibleEmployees: eligible,
    );

    final query = _searchQuery.trim().toLowerCase();
    final filtered = _offlineDb.where((emp) {
      final matchesFilter = switch (_activeFilter) {
        EmployeeFilter.all => true,
        EmployeeFilter.active => emp.isActive,
        EmployeeFilter.inactive => !emp.isActive,
        EmployeeFilter.eligible => emp.isEligibleForGreenHighlight(),
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return emp.name.toLowerCase().contains(query) ||
          emp.id.toLowerCase().contains(query) ||
          emp.designation.toLowerCase().contains(query) ||
          emp.department.toLowerCase().contains(query);
    }).toList();

    _employees
      ..clear()
      ..addAll(filtered);
    _currentPage = 1;
    _lastPage = 1;
  }

  Future<void> _loadOfflineDb() async {
    if (_offlineDbLoaded) return;
    _offlineDbLoaded = true;
    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(seconds: 2));
      final savedIds = prefs.getStringList(_newlyAddedStorageKey);
      if (savedIds != null) {
        _newlyAddedIds
          ..clear()
          ..addAll(savedIds.map((e) => e.toUpperCase()));
      }
      final raw = prefs.getString(_offlineStorageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final restored = decoded
          .whereType<Map<String, dynamic>>()
          .map(Employee.fromJson)
          .toList();
      if (restored.isNotEmpty) {
        _offlineDb
          ..clear()
          ..addAll(restored);
      }
    } catch (_) {
      // Keep default seeded employees if local preferences cannot be read.
    }
  }

  Future<void> _saveOfflineDb() async {
    try {
      final prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(seconds: 2));
      final payload = _offlineDb
          .map(
            (emp) => <String, dynamic>{
              ...emp.toJson(),
              if (emp.dbId != null) 'id': emp.dbId,
              'location': emp.location,
            },
          )
          .toList();
      await prefs.setString(_offlineStorageKey, jsonEncode(payload));
      await prefs.setStringList(
        _newlyAddedStorageKey,
        _newlyAddedIds.toList(),
      );
    } catch (_) {
      // Ignore persistence errors in unsupported/test environments.
    }
  }

  Future<Employee> _addOfflineEmployee(Employee employee) async {
    final duplicateCode = _offlineDb.any(
      (e) => e.id.toLowerCase() == employee.id.toLowerCase(),
    );
    if (duplicateCode) {
      throw ApiException('Employee code ${employee.id} already exists.');
    }
    final duplicateEmail = _offlineDb.any(
      (e) => e.email.toLowerCase() == employee.email.toLowerCase(),
    );
    if (duplicateEmail) {
      throw ApiException('Email ${employee.email} is already registered.');
    }

    final nextDbId =
        (_offlineDb.map((e) => e.dbId ?? 0).fold<int>(0, (a, b) => a > b ? a : b)) +
            1;
    final created = employee.copyWith(dbId: nextDbId);
    _offlineDb.insert(0, created);
    _newlyAddedIds.add(created.id.toUpperCase());
    _syncFromOfflineFallback();
    notifyListeners();
    await _saveOfflineDb();
    return created;
  }

  Future<Employee> _updateOfflineEmployee(Employee updated) async {
    final idx = _offlineDb.indexWhere(
      (e) =>
          (updated.dbId != null && e.dbId == updated.dbId) ||
          e.id == updated.id,
    );
    if (idx != -1) {
      _offlineDb[idx] = updated;
    }
    _syncFromOfflineFallback();
    notifyListeners();
    await _saveOfflineDb();
    return updated;
  }

  Future<void> _deleteOfflineEmployee(Employee employee) async {
    _offlineDb.removeWhere(
      (e) =>
          (employee.dbId != null && e.dbId == employee.dbId) ||
          e.id == employee.id,
    );
    _newlyAddedIds.remove(employee.id.toUpperCase());
    _syncFromOfflineFallback();
    notifyListeners();
    await _saveOfflineDb();
  }

  static final List<Employee> _fallbackEmployees = <Employee>[
    Employee(
      dbId: 1,
      id: 'EMP001',
      name: 'Aarthi Karthikeyan',
      email: 'aarthi@zylu.com',
      phone: '+91 9876543210',
      designation: 'Flutter Developer',
      department: 'Mobile Development',
      location: 'Bangalore',
      joiningDate: DateTime(2019, 1, 15),
      isActive: true,
      avatarVariant: 0,
    ),
    Employee(
      dbId: 2,
      id: 'EMP002',
      name: 'Karthik Subramanian',
      email: 'karthik.s@zylu.com',
      phone: '+91 9790166778',
      designation: 'Tech Lead',
      department: 'Engineering',
      location: 'Chennai',
      joiningDate: DateTime(2018, 5, 10),
      isActive: true,
      avatarVariant: 5,
    ),
    Employee(
      dbId: 3,
      id: 'EMP003',
      name: 'Meera Krishnan',
      email: 'meera.k@zylu.com',
      phone: '+91 9840977889',
      designation: 'Product Manager',
      department: 'Product',
      location: 'Bangalore',
      joiningDate: DateTime(2020, 4, 8),
      isActive: true,
      avatarVariant: 2,
    ),
    Employee(
      dbId: 4,
      id: 'EMP004',
      name: 'Suresh Babu',
      email: 'suresh.babu@zylu.com',
      phone: '+91 9841223344',
      designation: 'Senior QA Lead',
      department: 'QA',
      location: 'Chennai',
      joiningDate: DateTime(
        DateTime.now().year - 5,
        DateTime.now().month,
        DateTime.now().day,
      ),
      isActive: true,
      avatarVariant: 3,
    ),
    Employee(
      dbId: 5,
      id: 'EMP005',
      name: 'Rahul Sharma',
      email: 'rahul.sharma@zylu.com',
      phone: '+91 9845011223',
      designation: 'UI/UX Designer',
      department: 'Design',
      location: 'Bangalore',
      joiningDate: DateTime(2023, 6, 10),
      isActive: true,
      avatarVariant: 1,
    ),
    Employee(
      dbId: 6,
      id: 'EMP006',
      name: 'Priya Nair',
      email: 'priya.nair@zylu.com',
      phone: '+91 9884022334',
      designation: 'Backend Developer',
      department: 'IT',
      location: 'Chennai',
      joiningDate: DateTime(2022, 3, 22),
      isActive: true,
      avatarVariant: 4,
    ),
    Employee(
      dbId: 7,
      id: 'EMP007',
      name: 'Sneha Reddy',
      email: 'sneha.reddy@zylu.com',
      phone: '+91 9940155667',
      designation: 'QA Engineer',
      department: 'QA',
      location: 'Coimbatore',
      joiningDate: DateTime(2024, 2, 12),
      isActive: true,
      avatarVariant: 0,
    ),
    Employee(
      dbId: 8,
      id: 'EMP008',
      name: 'Vikram Singh',
      email: 'vikram.singh@zylu.com',
      phone: '+91 9811233445',
      designation: 'DevOps Engineer',
      department: 'Cloud',
      location: 'Chennai',
      joiningDate: DateTime(2018, 9, 5),
      isActive: false,
      avatarVariant: 3,
    ),
    Employee(
      dbId: 9,
      id: 'EMP009',
      name: 'Deepa Venkat',
      email: 'deepa.v@zylu.com',
      phone: '+91 9791234567',
      designation: 'Business Analyst',
      department: 'Product',
      location: 'Bangalore',
      joiningDate: DateTime(2019, 7, 14),
      isActive: false,
      avatarVariant: 2,
    ),
    Employee(
      dbId: 10,
      id: 'EMP010',
      name: 'Arjun Menon',
      email: 'arjun.menon@zylu.com',
      phone: '+91 9789088990',
      designation: 'HR Specialist',
      department: 'People Ops',
      location: 'Coimbatore',
      joiningDate: DateTime(2023, 8, 19),
      isActive: false,
      avatarVariant: 1,
    ),
  ];
}
