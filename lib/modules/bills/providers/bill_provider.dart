import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/biller.dart';

const List<Biller> billers = [
  Biller('Electricity', 'Utilities', Icons.bolt),
  Biller('Water', 'Utilities', Icons.water_drop),
  Biller('Gas', 'Utilities', Icons.local_fire_department),
  Biller('DTH', 'Entertainment', Icons.satellite_alt),
  Biller('Broadband', 'Telecom', Icons.wifi),
  Biller('Postpaid', 'Telecom', Icons.phone_android),
  Biller('Insurance', 'Finance', Icons.shield),
  Biller('FASTag', 'Transport', Icons.directions_car),
];

/// true while a bill payment is in progress.
class BillNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  /// Mock payment. Replace with ApiService.dio.post(ApiConstants.payBill).
  Future<bool> pay(String biller, String account, double amount) async {
    state = true;
    try {
      await Future<void>.delayed(const Duration(milliseconds: 800));
      return true;
    } finally {
      state = false;
    }
  }
}

final billProvider = NotifierProvider.autoDispose<BillNotifier, bool>(
  BillNotifier.new,
);
