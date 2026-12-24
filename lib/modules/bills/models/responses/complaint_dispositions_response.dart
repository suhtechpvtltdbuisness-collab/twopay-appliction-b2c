import '../../../../core/models/json.dart';

class ComplaintDispositionsResponse {
  final List<String> data;
  const ComplaintDispositionsResponse(this.data);

  factory ComplaintDispositionsResponse.fromJson(Json json) =>
      ComplaintDispositionsResponse(asStrings(json['data']));
}
