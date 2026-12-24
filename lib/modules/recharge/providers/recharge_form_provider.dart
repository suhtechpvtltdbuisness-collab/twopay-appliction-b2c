import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/operator.dart';
import '../models/plan.dart';
import '../models/requests/create_recharge_request.dart';
import '../repository/recharge_repository.dart';
import '../../../roots/routes.dart';
import '../../../utils/ui_actions.dart';
import '../../../widgets/input_card.dart';

typedef RechargeState = ({Operator? operator, Plan? plan, bool loading});

class RechargeFormNotifier extends Notifier<RechargeState> {
  String mobile = '';

  @override
  RechargeState build() {
    mobile = ref.read(authProvider) ?? '';
    return (operator: null, plan: null, loading: false);
  }

  /// Plans belong to an operator, so changing it drops the chosen plan.
  void selectOperator(Operator operator) => state = (operator: operator, plan: null, loading: state.loading);

  void selectPlan(Plan plan) => state = (operator: state.operator, plan: plan, loading: state.loading);

  void _loading(bool value) => state = (operator: state.operator, plan: state.plan, loading: value);

  Future<void> submit() async {
    hideKeyboard();
    final (:operator, :plan, loading: _) = state;
    if (!isValidMobile(mobile)) return toast('Enter a valid 10-digit mobile number');
    if (operator == null) return toast('Select an operator');
    if (plan == null) return toast('Select a plan');
    _loading(true);
    await guard(ref, () async {
      final id = (await ref.read(rechargeRepositoryProvider).createRecharge(
        CreateRechargeRequest(mobile: mobileDigits(mobile), operatorId: operator.id, planId: plan.id),
      )).orderId;
      if (ref.mounted) appNavigator.pushNamed(AppRoutes.review, arguments: id);
    });
    if (ref.mounted) _loading(false);
  }
}

final rechargeFormProvider = NotifierProvider.autoDispose<RechargeFormNotifier, RechargeState>(
  RechargeFormNotifier.new,
);
