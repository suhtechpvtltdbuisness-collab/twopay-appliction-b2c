import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/amount_option.dart';
import '../models/bill_draft.dart';
import '../models/bill_quote.dart';
import '../models/biller.dart';
import '../models/biller_plan.dart';
import '../models/requests/bill_params_request.dart';
import '../repository/bills_repository.dart';
import '../../../roots/routes.dart';
import '../../../utils/format.dart';
import '../../../utils/ui_actions.dart';

class BillerFormState {
  final Map<String, String> values;
  final BillQuote? quote;
  final BillerPlan? plan;
  final Set<String> options;
  final bool loading;

  const BillerFormState({
    this.values = const {},
    this.quote,
    this.plan,
    this.options = const {},
    this.loading = false,
  });

  BillerFormState copyWith({
    Map<String, String>? values,
    BillQuote? Function()? quote,
    BillerPlan? plan,
    Set<String>? options,
    bool? loading,
  }) => BillerFormState(
    values: values ?? this.values,
    quote: quote != null ? quote() : this.quote,
    plan: plan ?? this.plan,
    options: options ?? this.options,
    loading: loading ?? this.loading,
  );
}

/// A biller's form: fetch the bill, or enter an amount or plan to pay.
class BillerFormNotifier extends Notifier<BillerFormState> {
  BillerFormNotifier(this.billerId);
  final String billerId;

  /// The amount the customer typed, in rupees.
  String amount = '';
  String _validationId = '';

  @override
  BillerFormState build() => const BillerFormState();

  /// Any change to the details makes a fetched bill out of date.
  void edit(String name, String value) {
    _validationId = '';
    state = state.copyWith(values: {...state.values, name: value}, quote: () => null, options: const {});
  }

  void selectPlan(BillerPlan plan) => state = state.copyWith(plan: plan);

  void toggleOption(AmountOption option) {
    final chosen = {...state.options};
    if (!chosen.remove(option.name)) {
      // Only one option can replace the bill amount.
      if (option.kind == 'REPLACE') {
        chosen.removeAll([for (final o in state.quote!.amountOptions) if (o.kind == 'REPLACE') o.name]);
      }
      chosen.add(option.name);
    }
    state = state.copyWith(options: chosen);
  }

  /// The filled-in values, or null after telling the customer what is wrong.
  Map<String, String>? _params(Biller biller) {
    hideKeyboard();
    final params = <String, String>{};
    for (final input in biller.inputs) {
      final value = (state.values[input.name] ?? '').trim();
      final problem = input.check(value);
      if (problem != null) {
        toast(problem);
        return null;
      }
      if (value.isNotEmpty) params[input.name] = value;
    }
    return params;
  }

  Future<void> _run(Future<void> Function() action) async {
    state = state.copyWith(loading: true);
    await guard(ref, action);
    if (ref.mounted) state = state.copyWith(loading: false);
  }

  Future<void> fetchBill(Biller biller) async {
    final params = _params(biller);
    if (params == null) return;
    await _run(() async {
      final quote = (await ref.read(billsRepositoryProvider).fetchBill(BillParamsRequest(biller.id, params))).data;
      if (ref.mounted) state = state.copyWith(quote: () => quote);
    });
  }

  /// The typed rupees in paise.
  int? get _typedPaise {
    final v = double.tryParse(amount);
    return v == null || v <= 0 ? null : (v * 100).round();
  }

  int _billPaise(BillQuote q) {
    var total = q.amountPaise;
    for (final o in q.amountOptions.where((o) => o.kind == 'REPLACE' && state.options.contains(o.name))) {
      total = o.amountPaise;
    }
    for (final o in q.amountOptions.where((o) => o.kind == 'ADD' && state.options.contains(o.name))) {
      total += o.amountPaise;
    }
    return total;
  }

  void _next(BillDraft draft) => appNavigator.pushNamed(AppRoutes.paymentMethods, arguments: draft);

  void payFetched(Biller biller) {
    hideKeyboard();
    final q = state.quote!;
    final typed = _typedPaise;
    if (amount.isNotEmpty && typed == null) return toast('Enter a valid amount');
    if (typed != null) {
      if (biller.exactness == 'EXACT_AND_ABOVE' && typed < q.amountPaise) {
        return toast('Pay at least ${money(q.amountPaise)}');
      }
      if (biller.exactness == 'EXACT_AND_BELOW' && typed > q.amountPaise) {
        return toast('Pay at most ${money(q.amountPaise)}');
      }
    }
    _next(BillDraft(
      biller: biller,
      quoteId: q.quoteId,
      payPaise: typed ?? _billPaise(q),
      feePaise: q.convenienceFeePaise,
      amountPaise: typed,
      amountOptions: state.options.toList(),
    ));
  }

  Future<void> payDirect(Biller biller) async {
    final params = _params(biller);
    if (params == null) return;
    final plan = state.plan;
    final paise = biller.hasPlans ? plan?.amountPaise : _typedPaise;
    if (paise == null) return toast(biller.hasPlans ? 'Select a plan' : 'Enter the amount');
    await _run(() async {
      if (biller.mustValidate && _validationId.isEmpty) {
        _validationId = (await ref.read(billsRepositoryProvider).validateBill(
          BillParamsRequest(biller.id, params),
        )).validationId;
      }
      if (!ref.mounted) return;
      _next(BillDraft(
        biller: biller,
        validationId: _validationId,
        params: params,
        payPaise: paise,
        planId: biller.hasPlans ? plan!.id : '',
        amountPaise: biller.hasPlans ? null : paise,
      ));
    });
  }
}

final billerFormProvider = NotifierProvider.autoDispose.family<BillerFormNotifier, BillerFormState, String>(
  BillerFormNotifier.new,
);
