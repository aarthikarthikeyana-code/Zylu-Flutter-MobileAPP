import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/zylu_theme.dart';
import '../models/employee.dart';
import '../state/employee_store.dart';
import '../widgets/employee_avatar.dart';
import '../widgets/zylu_animations.dart';

/// Screen 2: Mobile Dashboard with Zylu workforce statistics and recent employees.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigateToDirectory,
    required this.onOpenEmployeeDetails,
  });

  final EmployeeStore store;
  final ValueChanged<EmployeeFilter> onNavigateToDirectory;
  final ValueChanged<Employee> onOpenEmployeeDetails;

  static final Uri _officeMapsUri = Uri.parse(
    'https://maps.app.goo.gl/K4TX7Q6K86XqR5di8',
  );

  Future<void> _openOfficeLocation(BuildContext context) async {
    try {
      final launched = await launchUrl(
        _officeMapsUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open Zylu HQ location in Maps.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open Maps. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning!';
    if (hour < 17) return 'Good Afternoon!';
    return 'Good Evening!';
  }

  void _showNotificationsSheet(BuildContext context) {
    final eligible = store.eligibleCount;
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
                'Notifications',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: ZyluColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              _NotificationTile(
                icon: Icons.workspace_premium_rounded,
                iconColor: ZyluColors.eligibleGreen,
                title: '$eligible Employees Eligible for Green Highlight',
                subtitle: 'Active staff with more than 5 years of service.',
              ),
              const SizedBox(height: 10),
              _NotificationTile(
                icon: Icons.people_alt_rounded,
                iconColor: ZyluColors.primaryRed,
                title: 'Workforce Synced',
                subtitle:
                    '${store.activeCount} active and ${store.inactiveCount} inactive records.',
              ),
              const SizedBox(height: 10),
              const _NotificationTile(
                icon: Icons.verified_user_rounded,
                iconColor: ZyluColors.textPrimary,
                title: 'Admin Session Active',
                subtitle: 'You have full directory management access.',
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final recent = store.recentEmployees;

    return SafeArea(
      child: RefreshIndicator(
        color: ZyluColors.primaryRed,
        onRefresh: store.refreshAll,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            if (store.isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(
                  color: ZyluColors.primaryRed,
                  backgroundColor: ZyluColors.primaryRedSoft,
                  minHeight: 3,
                ),
              ),
            if (store.isOfflineMode)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: ZyluColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ZyluColors.borderLight),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: ZyluColors.textSecondary,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Demo Mode (Local In-Memory Data — Not Saved to MySQL)',
                        style: TextStyle(
                          color: ZyluColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (store.errorMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: ZyluColors.primaryRedTint,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: ZyluColors.primaryRed.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      color: ZyluColors.primaryRed,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        store.errorMessage!,
                        style: const TextStyle(
                          color: ZyluColors.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: store.refreshAll,
                      child: const Text(
                        'Retry',
                        style: TextStyle(
                          color: ZyluColors.primaryRed,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          // Top greeting & notification row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting(),
                      style: const TextStyle(
                        color: ZyluColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      onSelected: (value) {
                        if (value == 'eligible') {
                          onNavigateToDirectory(EmployeeFilter.eligible);
                        } else if (value == 'all') {
                          onNavigateToDirectory(EmployeeFilter.all);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'all',
                          child: Text('View All Employees'),
                        ),
                        PopupMenuItem(
                          value: 'eligible',
                          child: Text('View 5+ Yrs Eligible'),
                        ),
                      ],
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Admin',
                            style: TextStyle(
                              color: ZyluColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20,
                            color: ZyluColors.textPrimary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _showNotificationsSheet(context),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: ZyluColors.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ZyluColors.borderLight),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: ZyluColors.textPrimary,
                        size: 24,
                      ),
                      Positioned(
                        top: 7,
                        right: 7,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: const BoxDecoration(
                            color: ZyluColors.primaryRed,
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            '3',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Main Title
          const Text(
            'Employee\nManagement',
            style: TextStyle(
              color: ZyluColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.6,
            ),
          ),

          const SizedBox(height: 16),

          // 3D Office Building Hero Card
          Container(
            height: 146,
            decoration: BoxDecoration(
              color: ZyluColors.surfaceLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ZyluColors.borderLight),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/dashboard_building.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.apartment_rounded,
                      size: 64,
                      color: ZyluColors.primaryRed,
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  bottom: 12,
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: () => _openOfficeLocation(context),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 13,
                              color: ZyluColors.primaryRed,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Zylu HQ',
                              style: TextStyle(
                                color: ZyluColors.textPrimary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2x2 Statistics Grid
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 126,
            ),
            children: [
              _StatCard(
                count: store.totalCount,
                label: 'Total Employees',
                icon: Icons.groups_rounded,
                iconColor: ZyluColors.primaryRed,
                iconBg: ZyluColors.primaryRedSoft,
                onTap: () => onNavigateToDirectory(EmployeeFilter.all),
              ),
              _StatCard(
                count: store.activeCount,
                label: 'Active Employees',
                icon: Icons.check_circle_rounded,
                iconColor: ZyluColors.eligibleGreen,
                iconBg: ZyluColors.eligibleGreenSurface,
                onTap: () => onNavigateToDirectory(EmployeeFilter.active),
              ),
              _StatCard(
                count: store.inactiveCount,
                label: 'Inactive Employees',
                icon: Icons.person_off_rounded,
                iconColor: const Color(0xFF475569),
                iconBg: const Color(0xFFE2E8F0),
                onTap: () => onNavigateToDirectory(EmployeeFilter.inactive),
              ),
              _StatCard(
                count: store.eligibleCount,
                label: '5+ Years & Active',
                icon: Icons.workspace_premium_rounded,
                iconColor: ZyluColors.eligibleGreen,
                iconBg: ZyluColors.eligibleGreenSurface,
                onTap: () => onNavigateToDirectory(EmployeeFilter.eligible),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Recent Employees Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Employees',
                style: TextStyle(
                  color: ZyluColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              InkWell(
                onTap: () => onNavigateToDirectory(EmployeeFilter.all),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: TextStyle(
                          color: ZyluColors.primaryRed,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: ZyluColors.primaryRed,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Recent Employees List
          if (recent.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: ZyluColors.surfaceLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text('No employees added yet.'),
              ),
            )
          else
            ...recent.map((emp) {
              final eligible = emp.isEligibleForGreenHighlight();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: ZyluColors.surfaceCard,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => onOpenEmployeeDetails(emp),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: ZyluColors.borderLight),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          EmployeeAvatar(
                            initials: emp.initials,
                            variant: emp.avatarVariant,
                            radius: 22,
                            highlightEligible: eligible,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  emp.name,
                                  style: const TextStyle(
                                    color: ZyluColors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  emp.designation,
                                  style: const TextStyle(
                                    color: ZyluColors.textSecondary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (eligible)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: ZyluColors.eligibleGreen,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                '5+ Yrs',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          else
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: ZyluColors.textMuted,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.count,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  final int count;
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ZyluScaleTap(
      child: Material(
        color: ZyluColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ZyluColors.borderLight),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: count),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return Text(
                      '$value',
                      style: const TextStyle(
                        color: ZyluColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ZyluColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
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

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ZyluColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: ZyluColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: ZyluColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
