import '../../../../core/models/json.dart';
import '../bill_category.dart';

class BillCategoriesResponse {
  final List<BillCategory> data;
  const BillCategoriesResponse(this.data);

  factory BillCategoriesResponse.fromJson(Json json) => BillCategoriesResponse([
    for (final e in json['data'] as List) BillCategory.fromJson(asJson(e)),
  ]);
}
