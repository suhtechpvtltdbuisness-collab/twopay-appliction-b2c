import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_colors.dart';
import '../providers/recharge_provider.dart';
import '../../../utils/snackbar_util.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_header.dart';

class RechargeScreen extends ConsumerStatefulWidget {
  const RechargeScreen({super.key});

  @override
  ConsumerState<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends ConsumerState<RechargeScreen> {
  final _mobile = TextEditingController();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _mobile.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final amount = double.tryParse(_amount.text);
    if (_mobile.text.length != 10 || amount == null || amount <= 0) {
      SnackbarUtil.showError('Invalid', 'Enter a valid number and amount');
      return;
    }
    final ok = await ref
        .read(rechargeProvider.notifier)
        .submit(_mobile.text, amount);
    if (!mounted) return;
    if (ok) {
      SnackbarUtil.showSuccess('Success', 'Recharge of ₹$amount successful');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rechargeProvider);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const AppHeader(
            title: 'Mobile Recharge',
            subtitle: 'Top up any prepaid number',
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: _mobile,
                        label: 'Mobile number',
                        hint: '10-digit mobile number',
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        digitsOnly: true,
                        prefixIcon: Icons.phone_outlined,
                      ),
                      const SizedBox(height: 16),
                      Text('Operator', style: text.titleSmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          for (final o in rechargeOperators)
                            ChoiceChip(
                              label: Text(o),
                              labelStyle: text.labelMedium?.copyWith(
                                color: state.operator == o
                                    ? AppColors.white
                                    : AppColors.ink,
                              ),
                              selected: state.operator == o,
                              selectedColor: AppColors.primary,
                              backgroundColor: AppColors.soft,
                              checkmarkColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                              shape: const StadiumBorder(
                                side: BorderSide(color: AppColors.line),
                              ),
                              onSelected: (_) => ref
                                  .read(rechargeProvider.notifier)
                                  .selectOperator(o),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _amount,
                        label: 'Amount (₹)',
                        hint: 'e.g. 299',
                        keyboardType: TextInputType.number,
                        digitsOnly: true,
                        prefixIcon: Icons.currency_rupee,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Recharge Now',
                  loading: state.loading,
                  onPressed: _pay,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
