import '../../../core/models/json.dart';

class AmountOption {
  /// `REPLACE` pays this instead of the bill amount, `ADD` pays it on top.
  final String name, kind;
  final int amountPaise;
  const AmountOption(this.name, this.kind, this.amountPaise);

  factory AmountOption.fromJson(Json j) => AmountOption(
    asString(j['name']),
    asString(j['kind']),
    asInt(j['amountPaise']) ?? 0,
  );
}
