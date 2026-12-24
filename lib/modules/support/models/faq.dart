import '../../../core/models/json.dart';

class Faq {
  final String question, answer;
  const Faq(this.question, this.answer);
  factory Faq.fromJson(Json j) =>
      Faq(asString(j['question']), asString(j['answer']));
}
