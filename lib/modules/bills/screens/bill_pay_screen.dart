import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants/app_colors.dart';
import '../models/biller.dart';
import '../providers/bill_provider.dart';
import '../../../utils/snackbar_util.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_header.dart';
import '../../../widgets/icon_badge.dart';

class BillPayScreen extends ConsumerWidget {
  const BillPayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const AppHeader(
            title: 'Bill Payments',
            subtitle: 'Choose a biller to pay',
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 150,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
            ),
            itemCount: billers.length,
            itemBuilder: (context, i) {
              final b = billers[i];
              return AppCard(
                padding: const EdgeInsets.all(12),
                onTap: () => _openSheet(context, b),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconBadge(icon: b.icon, color: AppColors.primary),
                    const SizedBox(height: 10),
                    Text(
                      b.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall,
                    ),
                    Text(
                      b.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _openSheet(BuildContext context, Biller b) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _PaySheet(biller: b),
    );
  }
}

class _PaySheet extends ConsumerStatefulWidget {
  final Biller biller;
  const _PaySheet({required this.biller});

  @override
  ConsumerState<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends ConsumerState<_PaySheet> {
  final _account = TextEditingController();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _account.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final amount = double.tryParse(_amount.text);
    if (_account.text.isEmpty || amount == null || amount <= 0) {
      SnackbarUtil.showError('Invalid', 'Enter account number and amount');
      return;
    }
    await ref
        .read(billProvider.notifier)
        .pay(widget.biller.name, _account.text, amount);
    if (!mounted) return;
    Navigator.pop(context);
    SnackbarUtil.showSuccess(
      'Success',
      '${widget.biller.name} bill of ₹$amount paid',
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pay ${widget.biller.name} bill',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _account,
            label: 'Account / Consumer number',
            prefixIcon: Icons.numbers,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _amount,
            label: 'Amount (₹)',
            keyboardType: TextInputType.number,
            digitsOnly: true,
            prefixIcon: Icons.currency_rupee,
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Pay Now',
            loading: ref.watch(billProvider),
            onPressed: _pay,
          ),
        ],
      ),
    );
  }
}
