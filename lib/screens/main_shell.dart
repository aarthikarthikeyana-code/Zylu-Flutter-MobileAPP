import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../state/employee_store.dart';
import '../widgets/zylu_animations.dart';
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
  final List<int> _tabHistory = <int>[0];

  int get _tabIndex => _tabHistory.last;

  void _selectTab(int index) {
    if (index == _tabIndex) return;
    setState(() {
      _tabHistory.add(index);
      if (_tabHistory.length > 20) {
        _tabHistory.removeAt(0);
      }
    });
  }

  void _goBackToPreviousTab() {
    if (_tabHistory.length > 1) {
      setState(() => _tabHistory.removeLast());
    } else if (_tabIndex != 0) {
      setState(() {
        _tabHistory
          ..clear()
          ..add(0);
      });
    }
  }

  void _openDirectoryWithFilter(EmployeeFilter filter) {
    widget.store.setFilter(filter);
    _selectTab(1);
  }

  void _openEmployeeDetails(Employee employee) {
    Navigator.push(
      context,
      ZyluRoute.slideFade<void>(
        EmployeeDetailsScreen(
          employeeId: employee.dbId?.toString() ?? employee.id,
          store: widget.store,
        ),
      ),
    );
  }

  void _openAddEmployee() {
    Navigator.push(
      context,
      ZyluRoute.slideFade<void>(AddEmployeeScreen(store: widget.store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        return PopScope(
          canPop: _tabHistory.length <= 1 && _tabIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _goBackToPreviousTab();
            }
          },
          child: Scaffold(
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
                  onBackToHome: _goBackToPreviousTab,
                  onOpenEmployeeDetails: _openEmployeeDetails,
                ),
                ReportsScreen(
                  store: widget.store,
                  onViewEligible: () =>
                      _openDirectoryWithFilter(EmployeeFilter.eligible),
                  onBackToHome: _goBackToPreviousTab,
                ),
                ProfileScreen(
                  onLogout: widget.onLogout,
                  onBackToHome: _goBackToPreviousTab,
                ),
              ],
            ),
            bottomNavigationBar: ZyluBottomNav(
              currentIndex: _tabIndex,
              onTabSelected: _selectTab,
              onAddPressed: _openAddEmployee,
            ),
          ),
        );
      },
    );
  }
}
