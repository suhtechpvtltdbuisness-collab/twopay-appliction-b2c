import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_strings.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_header.dart';
import '../../../widgets/icon_badge.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mobile = ref.watch(profileMobileProvider);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          AppHeader(
            leading: const CircleAvatar(
              radius: 34,
              backgroundColor: AppColors.white,
              child: Icon(
                Icons.person_rounded,
                size: 38,
                color: AppColors.primary,
              ),
            ),
            title: '+91 $mobile',
            subtitle: 'Customer',
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Support', style: text.titleMedium),
                const SizedBox(height: 14),
                const AppCard(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      ListTile(
                        leading: IconBadge(
                          icon: Icons.email_outlined,
                          color: Color(0xFF2563EB),
                          size: 42,
                        ),
                        title: Text(AppStrings.supportEmail),
                      ),
                      ListTile(
                        leading: IconBadge(
                          icon: Icons.phone_outlined,
                          color: AppColors.primary,
                          size: 42,
                        ),
                        title: Text(AppStrings.supportPhone),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppCard(
                  onTap: () => ref.read(authProvider.notifier).logout(),
                  child: Row(
                    children: [
                      const IconBadge(
                        icon: Icons.logout_rounded,
                        color: AppColors.errorRed,
                        size: 42,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        AppStrings.logout,
                        style: text.titleSmall?.copyWith(
                          color: AppColors.errorRed,
                        ),
                      ),
                    ],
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
