import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_container.dart';
import '../providers/user_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.glassFill,
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: const Icon(Icons.arrow_back,
                            color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Settings',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Profile Card
                GlassContainer(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Colors.orange.shade200,
                              Colors.orange.shade100,
                            ],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : 'A',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 22),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.email.isEmpty ? 'Not signed in' : user.email,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.glassFill,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: const Icon(Icons.edit,
                            color: AppColors.textSecondary, size: 18),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // General Section
                _sectionLabel(context, 'GENERAL'),
                const SizedBox(height: 12),
                GlassContainer(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      _settingsTile(
                        context,
                        icon: Icons.notifications_outlined,
                        iconColor: AppColors.accentOrange,
                        title: 'Notifications',
                        trailing: 'On',
                      ),
                      const Divider(color: AppColors.glassBorder, height: 1),
                      _settingsTile(
                        context,
                        icon: Icons.palette_outlined,
                        iconColor: AppColors.accentPurple,
                        title: 'Appearance',
                        trailing: 'Dark',
                      ),
                      const Divider(color: AppColors.glassBorder, height: 1),
                      _settingsTile(
                        context,
                        icon: Icons.language,
                        iconColor: AppColors.accentBlue,
                        title: 'Language',
                        trailing: 'English',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Data Section
                _sectionLabel(context, 'DATA'),
                const SizedBox(height: 12),
                GlassContainer(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      _settingsTile(
                        context,
                        icon: Icons.cloud_upload_outlined,
                        iconColor: AppColors.accentGreen,
                        title: 'Backup & Sync',
                        trailing: 'Auto',
                      ),
                      const Divider(color: AppColors.glassBorder, height: 1),
                      _settingsTile(
                        context,
                        icon: Icons.download_outlined,
                        iconColor: AppColors.accentBlue,
                        title: 'Export Data',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // About Section
                _sectionLabel(context, 'ABOUT'),
                const SizedBox(height: 12),
                GlassContainer(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      _settingsTile(
                        context,
                        icon: Icons.info_outline,
                        iconColor: AppColors.textSecondary,
                        title: 'About Plan.it',
                        trailing: 'v1.0.0',
                      ),
                      const Divider(color: AppColors.glassBorder, height: 1),
                      _settingsTile(
                        context,
                        icon: Icons.logout,
                        iconColor: AppColors.accentRed,
                        title: 'Sign Out',
                        isDestructive: true,
                        onTap: () {
                          context.read<UserProvider>().signOut();
                          context.go('/sign-in');
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Text(
      label,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
    );
  }

  Widget _settingsTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    String? trailing,
    bool isDestructive = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isDestructive ? AppColors.accentRed : Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 13),
              ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
