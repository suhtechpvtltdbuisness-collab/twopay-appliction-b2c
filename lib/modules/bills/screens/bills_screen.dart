import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';
import 'bill_list.dart';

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
  final Map<String, String> _values = {};
  BillQuote? _quote;
  String _validationId = '';
  BillerPlan? _plan;
  String _amount = '';
  final Set<String> _options = {};
  bool _loading = false;

  /// Any change to the details makes a fetched bill out of date.
  void _edit(String name, String value) => setState(() {
    _values[name] = value;
    _quote = null;
    _validationId = '';
    _options.clear();
  });

  /// The filled-in values, or null after telling the customer what is wrong.
  Map<String, String>? _params(Biller biller) {
    FocusScope.of(context).unfocus();
    final params = <String, String>{};
    for (final input in biller.inputs) {
      final value = (_values[input.name] ?? '').trim();
      final problem = input.check(value);
      if (problem != null) {
        showMessage(context, problem);
        return null;
      }
      if (value.isNotEmpty) params[input.name] = value;
    }
    return params;
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    await attempt(context, action);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _fetch(Biller biller) async {
    final params = _params(biller);
    if (params == null) return;
    await _run(() async {
      final quote = await ref.read(repositoryProvider).fetchBill(biller.id, params);
      if (mounted) setState(() => _quote = quote);
    });
  }

  /// Rupees typed by the customer, in paise.
  int? get _typedPaise {
    final v = double.tryParse(_amount);
    return v == null || v <= 0 ? null : (v * 100).round();
  }

  int _billPaise(BillQuote q) {
    var total = q.amountPaise;
    for (final o in q.amountOptions.where((o) => o.kind == 'REPLACE' && _options.contains(o.name))) {
      total = o.amountPaise;
    }
    for (final o in q.amountOptions.where((o) => o.kind == 'ADD' && _options.contains(o.name))) {
      total += o.amountPaise;
    }
    return total;
  }

  void _next(BillDraft draft) => Navigator.pushNamed(context, AppRoutes.paymentMethods, arguments: draft);

  void _payFetched(Biller biller, BillQuote q) {
    FocusScope.of(context).unfocus();
    final typed = _typedPaise;
    if (_amount.isNotEmpty && typed == null) return showMessage(context, 'Enter a valid amount');
    if (typed != null) {
      if (biller.exactness == 'EXACT_AND_ABOVE' && typed < q.amountPaise) {
        return showMessage(context, 'Pay at least ${money(q.amountPaise)}');
      }
      if (biller.exactness == 'EXACT_AND_BELOW' && typed > q.amountPaise) {
        return showMessage(context, 'Pay at most ${money(q.amountPaise)}');
      }
    }
    _next(BillDraft(
      biller: biller,
      quoteId: q.quoteId,
      payPaise: typed ?? _billPaise(q),
      feePaise: q.convenienceFeePaise,
      amountPaise: typed,
      amountOptions: _options.toList(),
    ));
  }

  Future<void> _payDirect(Biller biller) async {
    final params = _params(biller);
    if (params == null) return;
    final amount = biller.hasPlans ? _plan?.amountPaise : _typedPaise;
    if (amount == null) return showMessage(context, biller.hasPlans ? 'Select a plan' : 'Enter the amount');
    await _run(() async {
      if (biller.mustValidate && _validationId.isEmpty) {
        _validationId = await ref.read(repositoryProvider).validateBill(biller.id, params);
      }
      if (!mounted) return;
      _next(BillDraft(
        biller: biller,
        validationId: _validationId,
        params: params,
        payPaise: amount,
        planId: biller.hasPlans ? _plan!.id : '',
        amountPaise: biller.hasPlans ? null : amount,
      ));
    });
  }

  List<Widget> _form(Biller biller) {
    final c = context.c;
    InputCard input(String key, String label, ValueChanged<String> onChanged, {TextInputType keyboard = TextInputType.text}) => InputCard(
      key: ValueKey(key),
      label: label,
      initial: '',
      keyboard: keyboard,
      onChanged: onChanged,
      border: c.greenLine,
      labelStyle: ts(12, w6, c.mutedGreen),
      valueStyle: ts(15, w5, c.inkGreen),
    );
    final quote = _quote;
    return [
      for (final field in biller.inputs)
        if (field.options.isNotEmpty)
          RowCard(
            title: field.name,
            subtitle: _values[field.name] ?? 'Select',
            onTap: () async {
              final v = await pickOption(context, field.name, field.options);
              if (v != null) _edit(field.name, v);
            },
          )
        else
          input(
            'in-${field.name}',
            field.optional ? '${field.name} (optional)' : field.name,
            (v) => _edit(field.name, v),
            keyboard: field.type == 'NUMERIC' ? TextInputType.number : TextInputType.text,
          ),
      if (biller.canFetch && quote == null)
        TpButton('Fetch bill', kind: ButtonKind.green, loading: _loading, onTap: () => _fetch(biller)),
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
            selected: _options.contains(o.name),
            trailing: const SizedBox.shrink(),
            onTap: () => setState(() {
              if (_options.remove(o.name)) return;
              // Only one option can replace the bill amount.
              if (o.kind == 'REPLACE') {
                _options.removeAll([for (final x in quote.amountOptions) if (x.kind == 'REPLACE') x.name]);
              }
              _options.add(o.name);
            }),
          ),
        if (const ['ANY', 'EXACT_AND_ABOVE', 'EXACT_AND_BELOW'].contains(biller.exactness))
          input('other-amount', 'Other amount in ₹ (optional)', (v) => _amount = v, keyboard: const TextInputType.numberWithOptions(decimal: true)),
        TpButton('Continue to pay', kind: ButtonKind.green, onTap: () => _payFetched(biller, quote)),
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
                  selected: _plan?.id == p.id,
                  trailing: const SizedBox.shrink(),
                  onTap: () => setState(() => _plan = p),
                ),
            ],
          )
        else
          input('amount', 'Amount in ₹', (v) => _amount = v, keyboard: const TextInputType.numberWithOptions(decimal: true)),
        TpButton('Continue to pay', kind: ButtonKind.green, loading: _loading, onTap: () => _payDirect(biller)),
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
