import '../../../../core/models/json.dart';
import '../bill_quote.dart';

class FetchBillResponse {
  final BillQuote data;
  const FetchBillResponse(this.data);

  factory FetchBillResponse.fromJson(Json json) =>
      FetchBillResponse(BillQuote.fromJson(asJson(json['data'])));
}
