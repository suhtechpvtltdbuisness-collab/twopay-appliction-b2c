import '../../../core/models/json.dart';

class BillerInput {
  final String name, type, pattern;
  final bool optional;
  final int minLength, maxLength;
  final List<String> options;

  const BillerInput({
    required this.name,
    this.type = '',
    this.pattern = '',
    this.optional = false,
    this.minLength = 0,
    this.maxLength = 0,
    this.options = const [],
  });

  factory BillerInput.fromJson(Json j) => BillerInput(
    name: asString(j['name']),
    type: asString(j['type']),
    pattern: asString(j['pattern']),
    optional: j['optional'] == true,
    minLength: asInt(j['minLength']) ?? 0,
    maxLength: asInt(j['maxLength']) ?? 0,
    options: asStrings(j['options']),
  );

  /// Why [value] is not acceptable, or null when it is.
  String? check(String value) {
    if (value.isEmpty) return optional ? null : 'Enter $name';
    if (value.length < minLength ||
        (maxLength > 0 && value.length > maxLength)) {
      return '$name must be $minLength to $maxLength characters';
    }
    if (pattern.isNotEmpty) {
      try {
        if (!RegExp(pattern).hasMatch(value)) {
          return '$name is not in the right format';
        }
      } on FormatException {
        // The server still validates a pattern Dart cannot read.
      }
    }
    return null;
  }
}
