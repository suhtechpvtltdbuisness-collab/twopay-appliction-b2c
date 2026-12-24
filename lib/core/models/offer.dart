import 'json.dart';

class Offer {
  final String code, title, service;
  final int? discountPaise;
  final bool applicable;
  const Offer(
    this.code,
    this.title, {
    this.service = '',
    this.discountPaise,
    this.applicable = true,
  });

  factory Offer.fromJson(Json j) => Offer(
    asString(j['code']),
    asString(j['title']),
    service: asString(j['service']),
    discountPaise: asInt(j['discountPaise']),
    applicable: j['applicable'] != false,
  );
}
