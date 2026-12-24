import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/responses/otp_response.dart';
import '../../bills/models/bill_transaction.dart';
import '../../bills/models/complaint.dart';
import '../../bills/models/requests/bill_transactions_request.dart';
import '../../bills/models/requests/lookup_otp_request.dart';
import '../../bills/models/requests/raise_complaint_request.dart';
import '../../bills/models/requests/verify_lookup_otp_request.dart';
import '../../bills/providers/bills_provider.dart';
import '../../bills/repository/bills_repository.dart';
import '../../../utils/format.dart';
import '../../../utils/ui_actions.dart';
import '../../../widgets/input_card.dart';
import '../../../widgets/ui.dart';

class ComplaintsState {
  final String disposition;
  final Complaint? tracked;
  final OtpResponse? lookup;
  final List<BillTransaction>? found;

  /// Rebuilds the transaction id field when a search result fills it.
  final int picked;
  final bool busy;

  const ComplaintsState({
    this.disposition = '',
    this.tracked,
    this.lookup,
    this.found,
    this.picked = 0,
    this.busy = false,
  });

  ComplaintsState copyWith({
    String? disposition,
    Complaint? tracked,
    OtpResponse? Function()? lookup,
    List<BillTransaction>? Function()? found,
    int? picked,
    bool? busy,
  }) => ComplaintsState(
    disposition: disposition ?? this.disposition,
    tracked: tracked ?? this.tracked,
    lookup: lookup != null ? lookup() : this.lookup,
    found: found != null ? found() : this.found,
    picked: picked ?? this.picked,
    busy: busy ?? this.busy,
  );
}

/// Bharat Connect complaints: find a transaction, raise and track.
class ComplaintsNotifier extends Notifier<ComplaintsState> {
  ComplaintsNotifier(this.startTxnRefId);
  final String startTxnRefId;

  late String txnRefId = startTxnRefId;
  String description = '', trackId = '', mobile = '', otp = '';

  @override
  ComplaintsState build() => const ComplaintsState();

  Future<void> _run(Future<void> Function() action) async {
    hideKeyboard();
    state = state.copyWith(busy: true);
    await guard(ref, action);
    if (ref.mounted) state = state.copyWith(busy: false);
  }

  Future<void> chooseReason() => guard(ref, () async {
    final reasons = (await ref.read(billsRepositoryProvider).complaintDispositions()).data;
    if (!ref.mounted) return;
    // The navigator outlives every screen.
    // ignore: use_build_context_synchronously
    final v = await pickOption(appContext, 'Select a reason', reasons);
    if (v != null && ref.mounted) state = state.copyWith(disposition: v);
  });

  Future<void> raise() async {
    if (txnRefId.isEmpty) return toast('Enter the B-Connect transaction ID');
    if (state.disposition.isEmpty) return toast('Choose a reason');
    if (description.isEmpty) return toast('Describe the problem');
    await _run(() async {
      final id = (await ref.read(billsRepositoryProvider).raiseComplaint(
        RaiseComplaintRequest(txnRefId: txnRefId, disposition: state.disposition, description: description),
      )).complaintId;
      if (!ref.mounted) return;
      ref.invalidate(complaintsProvider);
      toast('Complaint registered: $id');
    });
  }

  Future<void> sendOtp() async {
    if (!isValidMobile(mobile)) return toast('Enter a valid 10-digit mobile number');
    await _run(() async {
      final request = await ref.read(billsRepositoryProvider).sendLookupOtp(LookupOtpRequest(mobileDigits(mobile)));
      if (!ref.mounted) return;
      otp = request.devOtp;
      state = state.copyWith(lookup: () => request, found: () => null);
    });
  }

  /// Payments of the last 90 days for the verified number.
  Future<void> search() async {
    if (otp.length != 6) return toast('Enter the 6-digit OTP');
    await _run(() async {
      final repository = ref.read(billsRepositoryProvider);
      final token = (await repository.verifyLookupOtp(
        VerifyLookupOtpRequest(requestId: state.lookup!.requestId, otp: otp),
      )).lookupToken;
      final found = (await repository.billTransactions(
        BillTransactionsRequest(
          mobile: mobileDigits(mobile),
          from: apiDate(today().subtract(const Duration(days: 90))),
          to: apiDate(today()),
          lookupToken: token,
        ),
      )).data;
      if (!ref.mounted) return;
      state = state.copyWith(found: () => found.where((t) => t.txnRefId.isNotEmpty).toList(), lookup: () => null);
    });
  }

  void useTransaction(String id) {
    txnRefId = id;
    state = state.copyWith(picked: state.picked + 1);
  }

  Future<void> track() async {
    if (trackId.isEmpty) return toast('Enter the complaint ID');
    await _run(() async {
      final complaint = (await ref.read(billsRepositoryProvider).trackComplaint(trackId)).data;
      if (ref.mounted) state = state.copyWith(tracked: complaint);
    });
  }
}

final complaintFormProvider = NotifierProvider.autoDispose.family<ComplaintsNotifier, ComplaintsState, String>(
  ComplaintsNotifier.new,
);
