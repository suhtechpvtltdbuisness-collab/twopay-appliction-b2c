import 'package:flutter_riverpod/flutter_riverpod.dart';

const List<String> rechargeOperators = ['Jio', 'Airtel', 'Vi', 'BSNL'];

class RechargeState {
  final String operator;
  final bool loading;
  const RechargeState({required this.operator, this.loading = false});

  RechargeState copyWith({String? operator, bool? loading}) => RechargeState(
    operator: operator ?? this.operator,
    loading: loading ?? this.loading,
  );
}

class RechargeNotifier extends Notifier<RechargeState> {
  @override
  RechargeState build() => RechargeState(operator: rechargeOperators.first);

  void selectOperator(String operator) =>
      state = state.copyWith(operator: operator);

  /// Mock recharge. Replace with ApiService.dio.post(ApiConstants.recharge).
  Future<bool> submit(String mobile, double amount) async {
    state = state.copyWith(loading: true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 800));
      return true;
    } finally {
      state = state.copyWith(loading: false);
    }
  }
}

final rechargeProvider =
    NotifierProvider.autoDispose<RechargeNotifier, RechargeState>(
      RechargeNotifier.new,
    );
