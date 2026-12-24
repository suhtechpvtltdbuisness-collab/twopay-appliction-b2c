import '../../../../core/models/contact.dart';
import '../../../../core/models/json.dart';
import '../../../../core/models/traveller.dart';

class BookBusRequest {
  final String quoteId, boardingPoint, droppingPoint, offerCode;
  final List<Traveller> passengers;
  final Contact contact;
  const BookBusRequest({
    required this.quoteId,
    required this.boardingPoint,
    required this.droppingPoint,
    required this.passengers,
    required this.contact,
    this.offerCode = '',
  });

  Json toJson() => {
    'quoteId': quoteId,
    'boardingPoint': boardingPoint,
    'droppingPoint': droppingPoint,
    'passengers': [for (final p in passengers) p.toJson()],
    'contact': contact.toJson(),
    if (offerCode.isNotEmpty) 'offerCode': offerCode,
  };
}
