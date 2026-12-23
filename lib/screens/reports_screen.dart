import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';
import '../state/employee_store.dart';
import '../widgets/zylu_3d_widgets.dart';
import '../widgets/zylu_animations.dart';

/// Workforce analytics & eligibility breakdown tab.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({
    super.key,
    required this.store,
    required this.onViewEligible,
    this.onBackToHome,
  });

  final EmployeeStore store;
  final VoidCallback onViewEligible;
  final VoidCallback? onBackToHome;

  @override
  Widget build(BuildContext context) {
    final total = store.totalCount;
    final active = store.activeCount;
    final eligible = store.eligibleCount;
    final activeRatio = total == 0 ? 0.0 : active / total;

    final eligibleRatio = total == 0 ? 0.0 : eligible / total;

    final Map<String, int> deptCounts = store.departmentCounts;

    return ZyluBackdrop(
      blushHeight: 220,
      child: SafeArea(
        child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              if (onBackToHome != null)
                IconButton(
                  onPressed: onBackToHome,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: ZyluColors.textPrimary,
                  ),
                ),
              if (onBackToHome != null) const SizedBox(width: 10),
              const Text(
                'Workforce Reports',
                style: TextStyle(
                  color: ZyluColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Live summary of Zylu employee status & tenure eligibility',
            style: TextStyle(
              color: ZyluColors.textSecondary,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 20),

          // Active & Eligible Progress Rings Card
          ZyluEntrance(
            delayMs: 60,
            child: Zylu3DCard(
              enableTilt: false,
              borderRadius: 22,
              padding: const EdgeInsets.all(18),
              boxShadow: ZyluShadows.elevated,
              child: Row(
                children: [
                  ZyluProgressRing(
                    progress: activeRatio,
                    color: ZyluColors.primaryRed,
                    size: 86,
                    strokeWidth: 9,
                    centerText: '${(activeRatio * 100).round()}%',
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Active Workforce Rate',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: ZyluColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$active of $total employees currently active',
                          style: const TextStyle(
                            color: ZyluColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            ZyluProgressRing(
                              progress: eligibleRatio,
                              color: ZyluColors.eligibleGreen,
                              size: 36,
                              strokeWidth: 4.5,
                              centerText: '${(eligibleRatio * 100).round()}%',
                              centerStyle: const TextStyle(
                                color: ZyluColors.eligibleGreen,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                '5+ Yrs Eligible Share',
                                style: TextStyle(
                                  color: ZyluColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Eligible Green Highlight Summary
          ZyluEntrance(
            delayMs: 140,
            child: Zylu3DCard(
              onTap: onViewEligible,
              borderRadius: 20,
              padding: const EdgeInsets.all(18),
              backgroundColor: ZyluColors.eligibleGreenSurface,
              borderColor: ZyluColors.eligibleGreenBorder,
              boxShadow: ZyluShadows.greenGlow,
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: ZyluColors.eligibleGreen,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: ZyluShadows.greenGlow,
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$eligible Eligible Employees',
                          style: const TextStyle(
                            color: ZyluColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Active staff with > 5 years tenure',
                          style: TextStyle(
                            color: ZyluColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: ZyluColors.eligibleGreen,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Department Breakdown',
            style: TextStyle(
              color: ZyluColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (store.hasMorePages) ...[
            const SizedBox(height: 2),
            const Text(
              'Showing loaded page employees',
              style: TextStyle(
                color: ZyluColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 10),
          ...deptCounts.entries.map((entry) {
            final deptRatio = total == 0 ? 0.0 : (entry.value / total);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Zylu3DCard(
                enableTilt: false,
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                boxShadow: ZyluShadows.card,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.key,
                          style: const TextStyle(
                            color: ZyluColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: ZyluColors.primaryRedTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${entry.value}',
                            style: const TextStyle(
                              color: ZyluColors.primaryRed,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: deptRatio),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) {
                          return LinearProgressIndicator(
                            value: v,
                            minHeight: 7,
                            backgroundColor: ZyluColors.surfaceLight,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              ZyluColors.primaryRed,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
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
