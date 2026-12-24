/// JSON helpers shared by every response model.
typedef Json = Map<String, dynamic>;

String asString(Object? v) => v == null ? '' : '$v';
int? asInt(Object? v) => v is num ? v.round() : int.tryParse(asString(v));
DateTime? asDate(Object? v) => DateTime.tryParse(asString(v));
Json asJson(Object? v) => v is Map ? v.cast<String, dynamic>() : const {};
List<String> asStrings(Object? v) =>
    v is List ? [for (final e in v) '$e'] : const [];
