import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';
import '../models/employee.dart';
import '../state/employee_store.dart';
import '../widgets/employee_avatar.dart';
import '../widgets/zylu_3d_widgets.dart';

/// Screen 3: Employee Directory with search, status chips, and green >5yr active highlight.
class EmployeeDirectoryScreen extends StatefulWidget {
  const EmployeeDirectoryScreen({
    super.key,
    required this.store,
    required this.onBackToHome,
    required this.onOpenEmployeeDetails,
  });

  final EmployeeStore store;
  final VoidCallback onBackToHome;
  final ValueChanged<Employee> onOpenEmployeeDetails;

  @override
  State<EmployeeDirectoryScreen> createState() =>
      _EmployeeDirectoryScreenState();
}

class _EmployeeDirectoryScreenState extends State<EmployeeDirectoryScreen> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.store.searchQuery);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      widget.store.setSearchQuery(value);
    });
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ZyluColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ZyluColors.borderLight,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Filter Employees',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: ZyluColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _FilterOptionTile(
                label: 'All Employees',
                count: widget.store.totalCount,
                selected: widget.store.activeFilter == EmployeeFilter.all,
                onTap: () {
                  widget.store.setFilter(EmployeeFilter.all);
                  Navigator.pop(context);
                },
              ),
              _FilterOptionTile(
                label: 'Active Only',
                count: widget.store.activeCount,
                selected: widget.store.activeFilter == EmployeeFilter.active,
                onTap: () {
                  widget.store.setFilter(EmployeeFilter.active);
                  Navigator.pop(context);
                },
              ),
              _FilterOptionTile(
                label: 'Inactive Only',
                count: widget.store.inactiveCount,
                selected: widget.store.activeFilter == EmployeeFilter.inactive,
                onTap: () {
                  widget.store.setFilter(EmployeeFilter.inactive);
                  Navigator.pop(context);
                },
              ),
              _FilterOptionTile(
                label: 'Eligible (Active & > 5 Years)',
                count: widget.store.eligibleCount,
                selected: widget.store.activeFilter == EmployeeFilter.eligible,
                accentColor: ZyluColors.eligibleGreen,
                onTap: () {
                  widget.store.setFilter(EmployeeFilter.eligible);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final employees = widget.store.filteredEmployees;
    final activeFilter = widget.store.activeFilter;

    return ZyluBackdrop(
      blushHeight: 200,
      child: SafeArea(
        child: Column(
        children: [
          // Top Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: widget.onBackToHome,
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: ZyluColors.textPrimary,
                ),
                const Expanded(
                  child: Text(
                    'Employees',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ZyluColors.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _showFilterSheet(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: ZyluColors.primaryRedSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: ZyluColors.primaryRed,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Search Input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: ZyluShadows.card,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  hintText: 'Search by name or ID...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: ZyluColors.textSecondary,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            widget.store.setSearchQuery('');
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),
          ),

          // Filter Chips Row
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              children: [
                _FilterChipPill(
                  label: 'All',
                  selected: activeFilter == EmployeeFilter.all,
                  onTap: () => widget.store.setFilter(EmployeeFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterChipPill(
                  label: 'Active',
                  selected: activeFilter == EmployeeFilter.active,
                  onTap: () => widget.store.setFilter(EmployeeFilter.active),
                ),
                const SizedBox(width: 8),
                _FilterChipPill(
                  label: 'Inactive',
                  selected: activeFilter == EmployeeFilter.inactive,
                  onTap: () => widget.store.setFilter(EmployeeFilter.inactive),
                ),
                const SizedBox(width: 8),
                _FilterChipPill(
                  label: 'Eligible',
                  icon: Icons.check_circle_rounded,
                  iconColor: ZyluColors.eligibleGreen,
                  selectedColor: ZyluColors.eligibleGreen,
                  selected: activeFilter == EmployeeFilter.eligible,
                  onTap: () => widget.store.setFilter(EmployeeFilter.eligible),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Employee List
          Expanded(
            child: widget.store.isLoading && employees.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(
                      color: ZyluColors.primaryRed,
                    ),
                  )
                : widget.store.errorMessage != null && employees.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.cloud_off_rounded,
                                size: 48,
                                color: ZyluColors.primaryRed,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.store.errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: ZyluColors.textSecondary,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton(
                                onPressed: widget.store.fetchDirectory,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : employees.isEmpty
                        ? RefreshIndicator(
                            color: ZyluColors.primaryRed,
                            onRefresh: widget.store.fetchDirectory,
                            child: ListView(
                              children: [
                                SizedBox(
                                  height: 320,
                                  child: Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(32),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 64,
                                            height: 64,
                                            decoration: const BoxDecoration(
                                              color: ZyluColors.surfaceLight,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.search_off_rounded,
                                              size: 32,
                                              color: ZyluColors.textMuted,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          const Text(
                                            'No matching employees',
                                            style: TextStyle(
                                              color: ZyluColors.textPrimary,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'Pull down to refresh or adjust your search/filter.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: ZyluColors.textSecondary,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            color: ZyluColors.primaryRed,
                            onRefresh: widget.store.fetchDirectory,
                            child: ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 8, 20, 28),
                              itemCount: employees.length +
                                  (widget.store.hasMorePages ? 1 : 0),
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                if (index == employees.length) {
                                  return Center(
                                    child: TextButton(
                                      onPressed: widget.store.isLoadingMore
                                          ? null
                                          : widget.store.loadMoreEmployees,
                                      child: widget.store.isLoadingMore
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: ZyluColors.primaryRed,
                                              ),
                                            )
                                          : const Text(
                                              'Load More Employees',
                                              style: TextStyle(
                                                color: ZyluColors.primaryRed,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                    ),
                                  );
                                }
                                final emp = employees[index];
                                return _EmployeeDirectoryCard(
                                  employee: emp,
                                  isNew: widget.store.isNewlyAdded(emp),
                                  onTap: () =>
                                      widget.onOpenEmployeeDetails(emp),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.iconColor,
    this.selectedColor = ZyluColors.primaryRed,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? iconColor;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? selectedColor : ZyluColors.surfaceLight,
        borderRadius: BorderRadius.circular(999),
        border: selected ? null : Border.all(color: ZyluColors.borderLight),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 16,
                    color: selected
                        ? Colors.white
                        : (iconColor ?? ZyluColors.textSecondary),
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : ZyluColors.textPrimary,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmployeeDirectoryCard extends StatelessWidget {
  const _EmployeeDirectoryCard({
    required this.employee,
    required this.onTap,
    this.isNew = false,
  });

  final Employee employee;
  final VoidCallback onTap;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final eligible = employee.isEligibleForGreenHighlight();

    return Zylu3DCard(
      onTap: onTap,
      borderRadius: 20,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      backgroundColor: eligible
          ? ZyluColors.eligibleGreenSurface
          : (isNew ? ZyluColors.primaryRedTint : ZyluColors.surfaceCard),
      borderColor: eligible
          ? ZyluColors.eligibleGreenBorder
          : (isNew
              ? ZyluColors.primaryRed.withValues(alpha: 0.42)
              : ZyluColors.borderLight),
      boxShadow: eligible
          ? ZyluShadows.greenGlow
          : (isNew ? ZyluShadows.redGlow : ZyluShadows.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Hero(
                tag: 'employee-avatar-${employee.id}',
                child: EmployeeAvatar(
                  initials: employee.initials,
                  variant: employee.avatarVariant,
                  radius: 26,
                  highlightEligible: eligible,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employee.name,
                      style: const TextStyle(
                        color: ZyluColors.textPrimary,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                        const SizedBox(height: 3),
                        Text(
                          '${employee.id} • ${employee.designation}',
                          style: const TextStyle(
                            color: ZyluColors.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${employee.department} • ${employee.location}',
                          style: const TextStyle(
                            color: ZyluColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: ZyluColors.textPrimary,
                    size: 22,
                  ),
                ],
              ),
              if (eligible || isNew) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (isNew)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: ZyluColors.primaryRed,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'NEWLY ADDED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    if (eligible)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: ZyluColors.eligibleGreen,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          '5+ Years • Active',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
  }
}

class _FilterOptionTile extends StatelessWidget {
  const _FilterOptionTile({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.accentColor = ZyluColors.primaryRed,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: selected ? accentColor : ZyluColors.textMuted,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: ZyluColors.textPrimary,
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: ZyluColors.surfaceLight,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '$count',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}
