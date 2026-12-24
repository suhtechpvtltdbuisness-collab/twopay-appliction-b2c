import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/recharge_repository.dart';
import '../models/operator.dart';
import '../models/plan.dart';

final operatorsProvider = FutureProvider.autoDispose<List<Operator>>(
  (ref) async => (await ref.watch(rechargeRepositoryProvider).operators()).data,
);
final plansProvider = FutureProvider.autoDispose.family<List<Plan>, String>(
  (ref, id) async => (await ref.watch(rechargeRepositoryProvider).plans(id)).data,
);
