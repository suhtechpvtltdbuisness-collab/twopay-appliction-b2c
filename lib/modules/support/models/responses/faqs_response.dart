import '../../../../core/models/json.dart';
import '../faq.dart';

class FaqsResponse {
  final List<Faq> data;
  const FaqsResponse(this.data);

  factory FaqsResponse.fromJson(Json json) => FaqsResponse([
    for (final e in json['data'] as List) Faq.fromJson(asJson(e)),
  ]);
}
