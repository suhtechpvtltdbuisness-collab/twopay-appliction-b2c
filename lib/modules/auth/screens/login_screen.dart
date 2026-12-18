import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_strings.dart';
import '../providers/auth_provider.dart';
import '../../../roots/routes.dart';
import '../../../utils/snackbar_util.dart';
import '../../../widgets/app_logo.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_header.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_text_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _mobile = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _loading = false;

  @override
  void dispose() {
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authProvider.notifier).sendOtp(_mobile.text);
      if (!mounted) return;
      Navigator.pushNamed(context, AppRoutes.otp, arguments: _mobile.text);
    } catch (_) {
      SnackbarUtil.showError('Error', 'Could not send OTP');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AppHeader(
              leading: AppLogo(size: 48),
              title: 'Welcome to TwoPay',
              subtitle: AppStrings.tagline,
              bottomPadding: 48,
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: AppCard(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(AppStrings.login, style: text.titleLarge),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _mobile,
                        label: AppStrings.enterMobile,
                        hint: AppStrings.mobileHint,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        digitsOnly: true,
                        prefixIcon: Icons.phone_outlined,
                        validator: (v) => (v == null || v.length != 10)
                            ? 'Enter a valid 10-digit number'
                            : null,
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        label: AppStrings.sendOtp,
                        loading: _loading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Text(
                AppStrings.copyright,
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
