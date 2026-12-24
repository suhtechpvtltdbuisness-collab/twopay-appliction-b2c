import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/format.dart';
import '../../../widgets/bottom_bar.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import '../providers/recharge_provider.dart';
import '../providers/recharge_form_provider.dart';

class RechargeScreen extends ConsumerStatefulWidget {
  const RechargeScreen({super.key});

  @override
  ConsumerState<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends ConsumerState<RechargeScreen> {
  Widget _field(TpIcons icon, String label, String? value, VoidCallback onTap, {String prompt = ''}) {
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
                  Text(value ?? prompt, style: value == null ? placeholderStyle(ts(15, w5, c.inkGreen), c) : ts(15, w5, c.inkGreen)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final state = ref.watch(rechargeFormProvider);
    final form = ref.read(rechargeFormProvider.notifier);
    final selected = state.operator;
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
            initial: form.mobile,
            mobile: true,
            icon: TpIcons.phone,
            border: c.greenLine,
            padding: const EdgeInsets.all(11),
            labelStyle: ts(12, w6, c.mutedGreen),
            valueStyle: ts(15, w5, c.inkGreen),
            onChanged: (v) => form.mobile = v,
          ),
          ...asyncList(
            ref.watch(operatorsProvider),
            onRetry: () => ref.invalidate(operatorsProvider),
            data: (operators) => [
              _field(TpIcons.chevronRight, 'Operator', selected?.name, prompt: 'Select operator', () async {
                final v = await pickOption(context, 'Select operator', [for (final o in operators) o.name]);
                if (v != null) form.selectOperator(operators.firstWhere((o) => o.name == v));
              }),
            ],
          ),
          if (selected != null) ...[
            const SectionTitle('Popular plans'),
            ...asyncList(
              ref.watch(plansProvider(selected.id)),
              onRetry: () => ref.invalidate(plansProvider(selected.id)),
              data: (plans) => [
                for (final p in plans)
                  RowCard(
                    title: money(p.amountPaise),
                    subtitle: '${p.description} · ${p.validity}',
                    vertical: 15,
                    selected: state.plan?.id == p.id,
                    trailing: const SizedBox.shrink(),
                    onTap: () => form.selectPlan(p),
                  ),
              ],
            ),
          ],
          TpButton('Continue to pay', kind: ButtonKind.green, loading: state.loading, onTap: form.submit),
        ],
      ),
    );
  }
}
