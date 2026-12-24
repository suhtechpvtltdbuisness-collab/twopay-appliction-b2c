import '../../../../core/models/json.dart';

class BusSearchRequest {
  final String from, to, date;
  const BusSearchRequest({
    required this.from,
    required this.to,
    required this.date,
  });

  Json toJson() => {'from': from, 'to': to, 'date': date};
}
