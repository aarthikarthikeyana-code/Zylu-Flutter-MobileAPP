import 'package:flutter/material.dart';
import '../core/theme/zylu_theme.dart';
import '../widgets/zylu_animations.dart';
import '../widgets/zylu_logo.dart';

/// Admin Profile & Zylu Workspace Info tab.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.onLogout,
  });

  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          const Center(child: ZyluLogo(scale: 0.85)),
          const SizedBox(height: 24),
          ZyluEntrance(
            delayMs: 60,
            child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ZyluColors.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ZyluColors.borderLight),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: ZyluColors.primaryRedSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    size: 36,
                    color: ZyluColors.primaryRed,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Zylu HR Admin',
                  style: TextStyle(
                    color: ZyluColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'admin@zylu.com',
                  style: TextStyle(
                    color: ZyluColors.textSecondary,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
          ),
          const SizedBox(height: 18),
          const ZyluEntrance(
            delayMs: 120,
            child: _ProfileTile(
              icon: Icons.verified_rounded,
              title: 'Tenure Rule',
              subtitle: 'Active employees > 5 years highlighted in #16A34A',
            ),
          ),
          const SizedBox(height: 10),
          const ZyluEntrance(
            delayMs: 170,
            child: _ProfileTile(
              icon: Icons.business_center_rounded,
              title: 'Organization',
              subtitle: 'Zylu Technologies Pvt. Ltd.',
            ),
          ),
          const SizedBox(height: 10),
          const ZyluEntrance(
            delayMs: 220,
            child: _ProfileTile(
              icon: Icons.phone_android_rounded,
              title: 'Application Version',
              subtitle: 'Zylu Employee Management v1.0.0',
            ),
          ),
          if (onLogout != null) ...[
            const SizedBox(height: 24),
            ZyluEntrance(
              delayMs: 260,
              child: ZyluScaleTap(
                child: OutlinedButton.icon(
                  onPressed: onLogout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ZyluColors.primaryRed,
                    side: const BorderSide(color: ZyluColors.primaryRed),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 19),
                  label: const Text(
                    'Logout',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ZyluColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: ZyluColors.primaryRed, size: 20),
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
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: ZyluColors.textSecondary,
                    fontSize: 12.5,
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
