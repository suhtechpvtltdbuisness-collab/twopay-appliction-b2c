import '../../../../core/models/json.dart';

class OfferPreviewResponse {
  final int discountPaise;
  const OfferPreviewResponse(this.discountPaise);

  factory OfferPreviewResponse.fromJson(Json json) =>
      OfferPreviewResponse(asInt(asJson(json['data'])['discountPaise']) ?? 0);
}
