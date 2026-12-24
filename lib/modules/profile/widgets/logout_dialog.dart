import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../widgets/ui.dart';
import '../../auth/providers/auth_provider.dart';

/// Asks before logging out. Logging out itself leaves for the welcome screen,
/// which closes the dialog too.
class LogoutDialog extends ConsumerStatefulWidget {
  const LogoutDialog({super.key});

  static Future<void> show(BuildContext context) =>
      showDialog<void>(context: context, builder: (_) => const LogoutDialog());

  @override
  ConsumerState<LogoutDialog> createState() => _LogoutDialogState();
}

class _LogoutDialogState extends ConsumerState<LogoutDialog> {
  bool _loading = false;

  Future<void> _logout() async {
    setState(() => _loading = true);
    try {
      await ref.read(authProvider.notifier).logout();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return PopScope(
      // Once confirmed, it cannot be dismissed half way.
      canPop: !_loading,
      child: Dialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 342),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Log out?', textAlign: TextAlign.center, style: ts(20, w7, c.ink)),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to log out? You will need an OTP to log in again.',
                  textAlign: TextAlign.center,
                  style: ts(14, w4, c.muted, height: 1.5),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: TpButton('Cancel', kind: ButtonKind.mint, onTap: _loading ? null : () => Navigator.pop(context)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: TpButton('Yes, log out', kind: ButtonKind.red, loading: _loading, onTap: _logout),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
