import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/bills_repository.dart';
import '../models/bill_category.dart';
import '../models/biller.dart';
import '../models/biller_plan.dart';
import '../models/complaint.dart';

final billCategoriesProvider = FutureProvider.autoDispose<List<BillCategory>>(
  (ref) async => (await ref.watch(billsRepositoryProvider).billCategories()).data,
);
final billerProvider = FutureProvider.autoDispose.family<Biller, String>(
  (ref, id) async => (await ref.watch(billsRepositoryProvider).biller(id)).data,
);
final billerPlansProvider = FutureProvider.autoDispose.family<List<BillerPlan>, String>(
  (ref, id) async => (await ref.watch(billsRepositoryProvider).billerPlans(id)).data,
);
final complaintsProvider = FutureProvider.autoDispose<List<Complaint>>(
  (ref) async => (await ref.watch(billsRepositoryProvider).complaints()).data,
);
