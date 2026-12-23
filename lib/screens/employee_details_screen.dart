import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';
import '../models/employee.dart';
import '../services/employee_api_service.dart';
import '../state/employee_store.dart';
import '../widgets/employee_avatar.dart';
import '../widgets/zylu_3d_widgets.dart';
import '../widgets/zylu_animations.dart';
import 'add_employee_screen.dart';

/// Screen 4: Structured Employee Profile & Employment Details with Edit/Delete actions.
class EmployeeDetailsScreen extends StatelessWidget {
  const EmployeeDetailsScreen({
    super.key,
    required this.employeeId,
    required this.store,
  });

  final String employeeId;
  final EmployeeStore store;

  Future<void> _confirmDelete(BuildContext context, Employee emp) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ZyluColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Employee',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Are you sure you want to remove ${emp.name} (${emp.id}) from Zylu?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: ZyluColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await store.deleteEmployee(emp);
        if (!context.mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${emp.name} removed from directory.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } on ApiException catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: ZyluColors.primaryRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final employee = store.findById(employeeId);
        if (employee == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Employee not found.')),
          );
        }

        final eligible = employee.isEligibleForGreenHighlight();

        return Scaffold(
          backgroundColor: ZyluColors.background,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (value) async {
                  if (value == 'toggle') {
                    try {
                      await store.toggleEmployeeStatus(employee);
                    } on ApiException catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.message),
                          backgroundColor: ZyluColors.primaryRed,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  } else if (value == 'edit') {
                    Navigator.push(
                      context,
                      ZyluRoute.slideFade<void>(
                        AddEmployeeScreen(
                          store: store,
                          existingEmployee: employee,
                        ),
                      ),
                    );
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(
                      employee.isActive
                          ? 'Mark as Inactive'
                          : 'Mark as Active',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit Details'),
                  ),
                ],
              ),
            ],
          ),
          body: ZyluBackdrop(
            blushHeight: 230,
            child: Column(
              children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    // Hero Avatar over curved Zylu red wave
                    SizedBox(
                      height: 152,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _ProfileBlobPainter(),
                            ),
                          ),
                          Hero(
                            tag: 'employee-avatar-${employee.id}',
                            child: EmployeeAvatar(
                              initials: employee.initials,
                              variant: employee.avatarVariant,
                              radius: 52,
                              highlightEligible: eligible,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      employee.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ZyluColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      employee.id,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ZyluColors.textSecondary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Status Pill (Green exclusively for Active + > 5 years)
                    Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        child: Container(
                          key: ValueKey<String>(
                            '${employee.isActive}-$eligible',
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 7,
                          ),
                        decoration: BoxDecoration(
                          color: eligible
                              ? ZyluColors.eligibleGreen
                              : (employee.isActive
                                  ? ZyluColors.surfaceLight
                                  : ZyluColors.primaryRedSoft),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (eligible) ...[
                              const Icon(
                                Icons.check_circle_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              eligible
                                  ? '5+ Years • Active'
                                  : (employee.isActive
                                      ? 'Active Employee'
                                      : 'Inactive Employee'),
                              style: TextStyle(
                                color: eligible
                                    ? Colors.white
                                    : (employee.isActive
                                        ? ZyluColors.textPrimary
                                        : ZyluColors.primaryRed),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Personal Information Section
                    const Text(
                      'Personal Information',
                      style: TextStyle(
                        color: ZyluColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ZyluEntrance(
                      delayMs: 50,
                      child: Zylu3DCard(
                        enableTilt: false,
                        borderRadius: 18,
                        padding: const EdgeInsets.all(14),
                        boxShadow: ZyluShadows.card,
                        child: Column(
                          children: [
                            _InfoRow(
                              icon: Icons.email_rounded,
                              value: employee.email,
                            ),
                            const SizedBox(height: 10),
                            _InfoRow(
                              icon: Icons.phone_rounded,
                              value: employee.phone,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Employment Details Section
                    const Text(
                      'Employment Details',
                      style: TextStyle(
                        color: ZyluColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ZyluEntrance(
                      delayMs: 110,
                      child: Zylu3DCard(
                        enableTilt: false,
                        borderRadius: 18,
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                        boxShadow: ZyluShadows.card,
                        child: Column(
                          children: [
                            _DetailItemRow(
                              icon: Icons.work_rounded,
                              label: 'Designation',
                              value: employee.designation,
                            ),
                            _DetailItemRow(
                              icon: Icons.business_rounded,
                              label: 'Department',
                              value: employee.department,
                            ),
                            _DetailItemRow(
                              icon: Icons.calendar_today_rounded,
                              label: 'Joining Date',
                              value: employee.formattedJoiningDate,
                            ),
                            _DetailItemRow(
                              icon: Icons.schedule_rounded,
                              label: 'Experience',
                              value: employee.experienceDisplay,
                            ),
                            _DetailItemRow(
                              icon: Icons.verified_user_rounded,
                              label: 'Status',
                              value: employee.isActive ? 'Active' : 'Inactive',
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (eligible) ...[
                      const SizedBox(height: 16),
                      ZyluEntrance(
                        delayMs: 160,
                        child: Zylu3DCard(
                          enableTilt: false,
                          borderRadius: 18,
                          padding: const EdgeInsets.all(14),
                          backgroundColor: ZyluColors.eligibleGreenSurface,
                          borderColor: ZyluColors.eligibleGreenBorder,
                          boxShadow: ZyluShadows.greenGlow,
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: ZyluShadows.card,
                                ),
                                child: const Icon(
                                  Icons.emoji_events_rounded,
                                  color: Color(0xFFD97706),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Eligible for Green Highlight',
                                      style: TextStyle(
                                        color: ZyluColors.textPrimary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Active employee with > 5 years',
                                      style: TextStyle(
                                        color: ZyluColors.textSecondary,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Bottom Edit / Delete Action Bar
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: const BoxDecoration(
                    color: ZyluColors.background,
                    border: Border(
                      top: BorderSide(color: ZyluColors.borderLight),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              ZyluRoute.slideFade<void>(
                                AddEmployeeScreen(
                                  store: store,
                                  existingEmployee: employee,
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: ZyluColors.surfaceLight,
                            foregroundColor: ZyluColors.textPrimary,
                            side: const BorderSide(
                              color: ZyluColors.borderLight,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.edit_rounded, size: 18),
                          label: const Text(
                            'Edit',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _confirmDelete(context, employee),
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: const Text('Delete'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ),
        );
      },
    );
  }
}

class _ProfileBlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final redPaint = Paint()
      ..color = ZyluColors.primaryRed
      ..style = PaintingStyle.fill;

    final leftWave = Path()
      ..moveTo(0, size.height * 0.56)
      ..quadraticBezierTo(
        size.width * 0.20,
        size.height * 0.16,
        size.width * 0.44,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.90,
        0,
        size.height * 0.72,
      )
      ..close();

    final rightWave = Path()
      ..moveTo(size.width * 0.62, size.height * 0.46)
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.24,
        size.width,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.86,
        size.height * 0.84,
        size.width * 0.58,
        size.height * 0.68,
      )
      ..close();

    canvas.drawPath(leftWave, redPaint);
    canvas.drawPath(rightWave, redPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.value,
  });

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: ZyluColors.primaryRedSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: ZyluColors.primaryRed, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: ZyluColors.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailItemRow extends StatelessWidget {
  const _DetailItemRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: ZyluColors.primaryRedSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: ZyluColors.primaryRed, size: 17),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: const TextStyle(
                color: ZyluColors.textSecondary,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: ZyluColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
