import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/bottom_bar.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../../auth/providers/auth_provider.dart';

class RechargeScreen extends ConsumerStatefulWidget {
  const RechargeScreen({super.key});

  @override
  ConsumerState<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends ConsumerState<RechargeScreen> {
  late String _mobile = ref.read(authProvider) ?? '';
  Operator? _operator;
  Plan? _plan;
  bool _loading = false;

  Widget _field(TpIcons icon, String label, String value, VoidCallback onTap) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Tap(
        onTap: onTap,
        color: c.card,
        border: c.greenLine,
        padding: const EdgeInsets.all(11),
        child: Row(
          children: [
            SquareIcon(icon, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: ts(12, w6, c.mutedGreen)),
                  const SizedBox(height: 4),
                  Text(value, style: ts(15, w5, c.inkGreen)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _continue() async {
    FocusScope.of(context).unfocus();
    if (!isValidMobile(_mobile)) return showMessage(context, 'Enter a valid 10-digit mobile number');
    if (_operator == null) return showMessage(context, 'Select an operator');
    if (_plan == null) return showMessage(context, 'Select a plan');
    setState(() => _loading = true);
    await attempt(context, () async {
      final id = await ref.read(repositoryProvider).createRecharge(
        mobile: mobileDigits(_mobile),
        operatorId: _operator!.id,
        planId: _plan!.id,
      );
      if (mounted) Navigator.pushNamed(context, AppRoutes.review, arguments: id);
    });
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      bottomNavigationBar: const TpBottomBar(standalone: true),
      body: GreenPage(
        kicker: 'SERVICES',
        title: 'Mobile recharge',
        subtitle: 'Prepaid plans',
        trailing: TpIcons.phone,
        subtitleGap: 14,
        headerBottom: 36,
        children: [
          InputCard(
            label: 'Mobile number',
            initial: _mobile,
            mobile: true,
            icon: TpIcons.phone,
            border: c.greenLine,
            padding: const EdgeInsets.all(11),
            labelStyle: ts(12, w6, c.mutedGreen),
            valueStyle: ts(15, w5, c.inkGreen),
            onChanged: (v) => _mobile = v,
          ),
          ...asyncList(
            ref.watch(operatorsProvider),
            onRetry: () => ref.invalidate(operatorsProvider),
            data: (operators) => [
              _field(TpIcons.chevronRight, 'Operator', _operator?.name ?? 'Select operator', () async {
                final v = await pickOption(context, 'Select operator', [for (final o in operators) o.name]);
                if (v != null) {
                  setState(() {
                    _operator = operators.firstWhere((o) => o.name == v);
                    _plan = null;
                  });
                }
              }),
            ],
          ),
          if (_operator != null) ...[
            const SectionTitle('Popular plans'),
            ...asyncList(
              ref.watch(plansProvider(_operator!.id)),
              onRetry: () => ref.invalidate(plansProvider(_operator!.id)),
              data: (plans) => [
                for (final p in plans)
                  RowCard(
                    title: money(p.amountPaise),
                    subtitle: '${p.description} · ${p.validity}',
                    vertical: 15,
                    selected: _plan?.id == p.id,
                    trailing: const SizedBox.shrink(),
                    onTap: () => setState(() => _plan = p),
                  ),
              ],
            ),
          ],
          TpButton('Continue to pay', kind: ButtonKind.green, loading: _loading, onTap: _continue),
        ],
      ),
    );
  }
}
