import '../../../core/models/json.dart';
import 'amount_option.dart';

class BillQuote {
  final String quoteId,
      customerName,
      consumerNumber,
      billDate,
      billPeriod,
      billNumber,
      dueDate;
  final int amountPaise, convenienceFeePaise;
  final List<AmountOption> amountOptions;

  const BillQuote({
    required this.quoteId,
    required this.amountPaise,
    this.convenienceFeePaise = 0,
    this.customerName = '',
    this.consumerNumber = '',
    this.billDate = '',
    this.billPeriod = '',
    this.billNumber = '',
    this.dueDate = '',
    this.amountOptions = const [],
  });

  factory BillQuote.fromJson(Json j) => BillQuote(
    quoteId: asString(j['quoteId']),
    amountPaise: asInt(j['amountPaise']) ?? 0,
    convenienceFeePaise: asInt(j['convenienceFeePaise']) ?? 0,
    customerName: asString(j['customerName']),
    consumerNumber: asString(j['consumerNumber']),
    billDate: asString(j['billDate']),
    billPeriod: asString(j['billPeriod']),
    billNumber: asString(j['billNumber']),
    dueDate: asString(j['dueDate']),
    amountOptions: [
      for (final e in j['amountOptions'] as List? ?? const [])
        AmountOption.fromJson(asJson(e)),
    ],
  );
}
