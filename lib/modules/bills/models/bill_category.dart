import '../../../core/models/json.dart';
import 'biller_summary.dart';

class BillCategory {
  final String id, name;
  final List<BillerSummary> billers;
  const BillCategory(this.id, this.name, this.billers);

  factory BillCategory.fromJson(Json j) =>
      BillCategory(asString(j['id']), asString(j['name']), [
        for (final b in j['billers'] as List? ?? const [])
          BillerSummary.fromJson(asJson(b)),
      ]);
}
