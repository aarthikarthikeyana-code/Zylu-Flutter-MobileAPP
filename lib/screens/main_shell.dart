import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../state/employee_store.dart';
import '../widgets/zylu_bottom_nav.dart';
import 'add_employee_screen.dart';
import 'dashboard_screen.dart';
import 'employee_details_screen.dart';
import 'employee_directory_screen.dart';
import 'profile_screen.dart';
import 'reports_screen.dart';

/// Main application shell hosting the 4 navigation tabs and center '+' Add action.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.store,
    this.onLogout,
  });

  final EmployeeStore store;
  final VoidCallback? onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;

  void _openDirectoryWithFilter(EmployeeFilter filter) {
    widget.store.setFilter(filter);
    setState(() => _tabIndex = 1);
  }

  void _openEmployeeDetails(Employee employee) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => EmployeeDetailsScreen(
          employeeId: employee.dbId?.toString() ?? employee.id,
          store: widget.store,
        ),
      ),
    );
  }

  void _openAddEmployee() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AddEmployeeScreen(store: widget.store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        return Scaffold(
          body: IndexedStack(
            index: _tabIndex,
            children: [
              DashboardScreen(
                store: widget.store,
                onNavigateToDirectory: _openDirectoryWithFilter,
                onOpenEmployeeDetails: _openEmployeeDetails,
              ),
              EmployeeDirectoryScreen(
                store: widget.store,
                onBackToHome: () => setState(() => _tabIndex = 0),
                onOpenEmployeeDetails: _openEmployeeDetails,
              ),
              ReportsScreen(
                store: widget.store,
                onViewEligible: () =>
                    _openDirectoryWithFilter(EmployeeFilter.eligible),
              ),
              ProfileScreen(onLogout: widget.onLogout),
            ],
          ),
          bottomNavigationBar: ZyluBottomNav(
            currentIndex: _tabIndex,
            onTabSelected: (index) => setState(() => _tabIndex = index),
            onAddPressed: _openAddEmployee,
          ),
        );
      },
    );
  }
}
