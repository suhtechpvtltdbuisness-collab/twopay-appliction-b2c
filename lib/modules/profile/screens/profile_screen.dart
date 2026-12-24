import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../roots/routes.dart';
import '../../../widgets/ui.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../utils/theme/theme_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final theme = ref.watch(themeProvider);
    void open(String route) => Navigator.pushNamed(context, route);
    return GreenPage(
      back: false,
      kicker: 'ACCOUNT',
      title: 'Profile',
      subtitle: 'Your account',
      trailing: TpIcons.user,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.card,
            border: Border.all(color: c.greenLine),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('App theme', style: ts(15, w6, c.inkGreen)),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final choice in AppThemeChoice.values) ...[
                    if (choice.index > 0) const SizedBox(width: 14),
                    Expanded(
                      child: Semantics(
                        selected: choice == theme,
                        child: Tap(
                          onTap: () => ref.read(themeProvider.notifier).select(choice),
                          color: choice == theme ? c.greenSoft : c.card,
                          border: choice == theme ? c.green : c.greenLine,
                          radius: 10,
                          child: SizedBox(
                            height: 36,
                            child: Center(
                              child: Text(
                                '${choice.name[0].toUpperCase()}${choice.name.substring(1)}',
                                style: ts(12, w6, c.inkGreen),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        RowCard(title: 'Personal details', onTap: () => open(AppRoutes.personalDetails)),
        RowCard(title: 'KYC (retailers)', onTap: () => open(AppRoutes.kyc)),
        RowCard(title: 'Saved passengers', onTap: () => open(AppRoutes.savedPassengers)),
        RowCard(title: 'My bill payments', onTap: () => open(AppRoutes.savedBillers)),
        RowCard(
          title: 'Language',
          subtitle: 'English • हिन्दी • తెలుగు',
          onTap: () async {
            final v = await pickOption(context, 'Select language', ['English', 'हिन्दी', 'తెలుగు']);
            if (v != null && v != 'English' && context.mounted) {
              showMessage(context, '$v translation is not available yet');
            }
          },
        ),
        RowCard(title: 'Help & support', onTap: () => open(AppRoutes.support)),
        RowCard(
          title: 'Log out',
          trailing: const SizedBox.shrink(),
          onTap: () => ref.read(authProvider.notifier).logout(),
        ),
      ],
    );
  }
}
