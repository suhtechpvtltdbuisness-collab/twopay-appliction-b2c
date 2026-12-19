import 'package:flutter/material.dart';
import '../../../data/demo_data.dart';
import '../../../data/models.dart';
import '../../../roots/routes.dart';
import '../../../widgets/bottom_bar.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';

class RechargeScreen extends StatefulWidget {
  const RechargeScreen({super.key});

  @override
  State<RechargeScreen> createState() => _RechargeScreenState();
}

class _RechargeScreenState extends State<RechargeScreen> {
  String _mobile = demoMobile;
  String _operator = operators.first;
  RechargePlan? _plan;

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

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!isValidMobile(_mobile)) {
      return showMessage(context, 'Enter a valid 10-digit mobile number');
    }
    final plan = _plan ?? rechargePlans.first;
    final order = rechargeOrder(plan, _mobile, _operator);
    // ₹299 opens the payment-method flow, ₹599 the review flow, as designed.
    Navigator.pushNamed(
      context,
      plan.price == 299 ? AppRoutes.paymentMethods : AppRoutes.review,
      arguments: order,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      bottomNavigationBar: const TpBottomBar(standalone: true),
      body: GreenPage(
        kicker: 'SERVICES',
        title: 'Mobile recharge',
        subtitle: 'Prepaid and postpaid',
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
          _field(TpIcons.chevronRight, 'Operator', '$_operator · demo operator', () async {
            final v = await pickOption(context, 'Select operator', operators);
            if (v != null) setState(() => _operator = v);
          }),
          const SectionTitle('Popular plans'),
          for (final p in rechargePlans)
            RowCard(
              title: '₹${p.price}',
              subtitle: 'Sample plan details',
              vertical: 15,
              selected: _plan == p,
              trailing: const SizedBox.shrink(),
              onTap: () => setState(() => _plan = p),
            ),
          TpButton('Continue to pay', kind: ButtonKind.green, onTap: _continue),
          const SizedBox(height: 2),
          if (_plan != null) Text('${_plan!.data} · ${_plan!.benefits}', textAlign: TextAlign.center, style: ts(11, w4, c.mutedGreen)),
        ],
      ),
    );
  }
}
