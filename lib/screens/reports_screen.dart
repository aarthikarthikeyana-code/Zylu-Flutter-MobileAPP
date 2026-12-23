import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';
import '../state/employee_store.dart';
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

    final Map<String, int> deptCounts = store.departmentCounts;

    return SafeArea(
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

          // Active Ratio Card
          ZyluEntrance(
            delayMs: 60,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: ZyluColors.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ZyluColors.borderLight),
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: activeRatio),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, animatedRatio, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Active Workforce Rate',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: ZyluColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${(animatedRatio * 100).round()}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              color: ZyluColors.primaryRed,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: animatedRatio,
                          minHeight: 10,
                          backgroundColor: ZyluColors.surfaceLight,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            ZyluColors.primaryRed,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$active of $total employees currently active',
                        style: const TextStyle(
                          color: ZyluColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Eligible Green Highlight Summary
          ZyluEntrance(
            delayMs: 140,
            child: ZyluScaleTap(
              child: InkWell(
            onTap: onViewEligible,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: ZyluColors.eligibleGreenSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ZyluColors.eligibleGreenBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: ZyluColors.eligibleGreen,
                      borderRadius: BorderRadius.circular(14),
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
          ...deptCounts.entries.map(
            (entry) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: ZyluColors.surfaceLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(
                      color: ZyluColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: ZyluColors.borderLight),
                    ),
                    child: Text(
                      '${entry.value}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
