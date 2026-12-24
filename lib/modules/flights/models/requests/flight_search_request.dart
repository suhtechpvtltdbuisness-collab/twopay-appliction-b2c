import '../../../../core/models/json.dart';

class FlightSearchRequest {
  final String from, to, date;
  final int adults, children, infants;
  const FlightSearchRequest({
    required this.from,
    required this.to,
    required this.date,
    this.adults = 1,
    this.children = 0,
    this.infants = 0,
  });

  Json toJson() => {
    'from': from,
    'to': to,
    'date': date,
    'adults': adults,
    'children': children,
    'infants': infants,
  };
}
