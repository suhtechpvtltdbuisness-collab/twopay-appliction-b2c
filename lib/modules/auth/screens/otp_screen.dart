import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_strings.dart';
import '../providers/auth_provider.dart';
import '../../../roots/routes.dart';
import '../../../utils/snackbar_util.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_header.dart';
import '../../../widgets/app_text_field.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String mobile;
  const OtpScreen({super.key, required this.mobile});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otp = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_otp.text.length != 6) {
      SnackbarUtil.showError('Invalid OTP', 'Enter the 6-digit OTP');
      return;
    }
    setState(() => _loading = true);
    final ok = await ref
        .read(authProvider.notifier)
        .verify(widget.mobile, _otp.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
    } else {
      SnackbarUtil.showError('Invalid OTP', 'Please try again');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          AppHeader(
            title: 'Verify OTP',
            subtitle: 'OTP sent to +91 ${widget.mobile}',
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Demo OTP: 123456',
                    style: text.bodySmall?.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _otp,
                    label: 'Enter OTP',
                    hint: '6-digit OTP',
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    digitsOnly: true,
                    prefixIcon: Icons.lock_outline,
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: AppStrings.verifyOtp,
                    loading: _loading,
                    onPressed: _verify,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      ref.read(authProvider.notifier).sendOtp(widget.mobile);
                      SnackbarUtil.showSuccess('OTP', 'OTP resent');
                    },
                    child: const Text(AppStrings.resendOtp),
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
