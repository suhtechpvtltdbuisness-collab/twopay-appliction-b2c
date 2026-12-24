import '../../../../core/models/contact.dart';
import '../../../../core/models/json.dart';
import '../../../../core/models/traveller.dart';

class BookFlightRequest {
  final String quoteId, offerCode;
  final List<Traveller> travellers;
  final Contact contact;
  const BookFlightRequest({
    required this.quoteId,
    required this.travellers,
    required this.contact,
    this.offerCode = '',
  });

  Json toJson() => {
    'quoteId': quoteId,
    'travellers': [for (final t in travellers) t.toJson()],
    'contact': contact.toJson(),
    if (offerCode.isNotEmpty) 'offerCode': offerCode,
  };
}
