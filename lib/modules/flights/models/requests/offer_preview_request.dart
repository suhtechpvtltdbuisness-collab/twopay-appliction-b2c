import '../../../../core/models/json.dart';

/// Checks a coupon before booking.
class OfferPreviewRequest {
  final String code, quoteId, service;
  final int travellers;
  const OfferPreviewRequest({
    required this.code,
    required this.quoteId,
    required this.travellers,
    this.service = 'FLIGHT',
  });

  Json toJson() => {
    'service': service,
    'code': code,
    'quoteId': quoteId,
    'travellers': travellers,
  };
}
