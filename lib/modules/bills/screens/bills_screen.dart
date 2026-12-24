import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import 'bill_list.dart';
import '../providers/bills_provider.dart';
import '../models/bill_category.dart';
import '../models/biller.dart';
import '../providers/biller_form_provider.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context) => GreenPage(
    kicker: 'MONEY',
    title: 'Bills',
    subtitle: 'Bharat Connect bill payments',
    trailing: TpIcons.wallet,
    children: [
      const SectionTitle('Choose a bill category'),
      const BillList(),
      TpButton('Bill complaints', kind: ButtonKind.green, onTap: () => Navigator.pushNamed(context, AppRoutes.complaints)),
    ],
  );
}

class BillersScreen extends StatefulWidget {
  final BillCategory category;
  const BillersScreen({super.key, required this.category});

  @override
  State<BillersScreen> createState() => _BillersScreenState();
}

class _BillersScreenState extends State<BillersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final shown = widget.category.billers.where((b) => b.name.toLowerCase().contains(_query.toLowerCase()));
    return GreenPage(
      kicker: 'BHARAT CONNECT',
      title: widget.category.name,
      subtitle: 'Choose your biller',
      trailing: TpIcons.wallet,
      children: [
        InputCard(
          label: 'Search biller',
          hint: 'Type a biller name',
          initial: '',
          onChanged: (v) => setState(() => _query = v),
          labelStyle: ts(12, w6, c.mutedGreen),
          valueStyle: ts(15, w5, c.inkGreen),
        ),
        for (final b in shown)
          RowCard(
            icon: BillList.icon(widget.category.id),
            title: b.name,
            onTap: () => Navigator.pushNamed(context, AppRoutes.biller, arguments: b.id),
          ),
      ],
    );
  }
}

/// The biller's form: fetch the bill, or enter an amount or plan to pay.
class BillerScreen extends ConsumerStatefulWidget {
  final String billerId;
  const BillerScreen({super.key, required this.billerId});

  @override
  ConsumerState<BillerScreen> createState() => _BillerScreenState();
}

class _BillerScreenState extends ConsumerState<BillerScreen> {
  List<Widget> _form(Biller biller) {
    final c = context.c;
    final state = ref.watch(billerFormProvider(widget.billerId));
    final form = ref.read(billerFormProvider(widget.billerId).notifier);
    InputCard input(String key, String label, ValueChanged<String> onChanged, {String hint = '', TextInputType keyboard = TextInputType.text}) => InputCard(
      key: ValueKey(key),
      label: label,
      hint: hint,
      initial: '',
      keyboard: keyboard,
      onChanged: onChanged,
      border: c.greenLine,
      labelStyle: ts(12, w6, c.mutedGreen),
      valueStyle: ts(15, w5, c.inkGreen),
    );
    final quote = state.quote;
    return [
      for (final field in biller.inputs)
        if (field.options.isNotEmpty)
          RowCard(
            title: field.name,
            subtitle: state.values[field.name] ?? 'Select',
            onTap: () async {
              final v = await pickOption(context, field.name, field.options);
              if (v != null) form.edit(field.name, v);
            },
          )
        else
          input(
            'in-${field.name}',
            field.optional ? '${field.name} (optional)' : field.name,
            (v) => form.edit(field.name, v),
            hint: field.type == 'NUMERIC' && field.minLength > 0 && field.minLength == field.maxLength
                ? '${field.minLength}-digit number'
                : 'As shown on your bill',
            keyboard: field.type == 'NUMERIC' ? TextInputType.number : TextInputType.text,
          ),
      if (biller.canFetch && quote == null)
        TpButton('Fetch bill', kind: ButtonKind.green, loading: state.loading, onTap: () => form.fetchBill(biller)),
      if (quote != null) ...[
        for (final (label, value) in [
          ('CUSTOMER NAME', quote.customerName),
          ('CUSTOMER NUMBER', quote.consumerNumber),
          ('BILL NUMBER', quote.billNumber),
          ('BILL DATE', quote.billDate),
          ('BILL PERIOD', quote.billPeriod),
          ('DUE DATE', _date(quote.dueDate)),
        ])
          if (value.isNotEmpty) InfoCard(label: label, value: value),
        InfoCard(label: 'BILL AMOUNT', value: money(quote.amountPaise), note: 'Convenience fee (CCF) ${money(quote.convenienceFeePaise)}', tinted: true),
        for (final o in quote.amountOptions)
          RowCard(
            title: o.name,
            subtitle: '${o.kind == 'ADD' ? 'Add' : 'Pay'} ${money(o.amountPaise)}',
            selected: state.options.contains(o.name),
            trailing: const SizedBox.shrink(),
            onTap: () => form.toggleOption(o),
          ),
        if (const ['ANY', 'EXACT_AND_ABOVE', 'EXACT_AND_BELOW'].contains(biller.exactness))
          input('other-amount', 'Other amount in ₹ (optional)', (v) => form.amount = v, hint: '500', keyboard: const TextInputType.numberWithOptions(decimal: true)),
        TpButton('Continue to pay', kind: ButtonKind.green, onTap: () => form.payFetched(biller)),
      ],
      if (quote == null && (biller.quickPay || !biller.canFetch)) ...[
        const SizedBox(height: 16),
        SectionTitle(biller.hasPlans ? 'Choose a plan' : 'Pay an amount'),
        if (biller.hasPlans)
          ...asyncList(
            ref.watch(billerPlansProvider(biller.id)),
            onRetry: () => ref.invalidate(billerPlansProvider(biller.id)),
            data: (plans) => [
              for (final p in plans)
                RowCard(
                  title: money(p.amountPaise),
                  subtitle: p.description,
                  selected: state.plan?.id == p.id,
                  trailing: const SizedBox.shrink(),
                  onTap: () => form.selectPlan(p),
                ),
            ],
          )
        else
          input('amount', 'Amount in ₹', (v) => form.amount = v, hint: '500', keyboard: const TextInputType.numberWithOptions(decimal: true)),
        TpButton('Continue to pay', kind: ButtonKind.green, loading: state.loading, onTap: () => form.payDirect(biller)),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(billerProvider(widget.billerId));
    return GreenPage(
      kicker: 'BHARAT CONNECT',
      title: value.value?.name ?? 'Biller',
      subtitle: value.value?.categoryName ?? '',
      trailing: TpIcons.wallet,
      children: asyncList(
        value,
        onRetry: () => ref.invalidate(billerProvider(widget.billerId)),
        data: _form,
      ),
    );
  }
}

/// Billers send dates as text; show a readable one when it parses.
String _date(String value) {
  final d = DateTime.tryParse(value);
  return d == null ? value : longDate(d);
}
