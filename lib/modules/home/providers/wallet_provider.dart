import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mock balance. Replace with ApiService.dio.get(ApiConstants.wallet).
final walletBalanceProvider = FutureProvider<double>((ref) async {
  await Future<void>.delayed(const Duration(milliseconds: 300));
  return 2450.50;
});
