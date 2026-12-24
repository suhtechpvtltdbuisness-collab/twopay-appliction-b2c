import '../../../core/models/json.dart';

class Ticket {
  final String id, subject, status, message;
  final DateTime? createdAt;
  final List<String> replies;
  const Ticket(
    this.id,
    this.subject,
    this.status,
    this.message,
    this.createdAt,
    this.replies,
  );

  factory Ticket.fromJson(Json j) => Ticket(
    asString(j['id']),
    asString(j['subject']),
    asString(j['status']),
    asString(j['message']),
    asDate(j['createdAt']),
    [
      for (final r in (j['replies'] ?? j['messages']) as List? ?? const [])
        r is Map ? asString(r['message'] ?? r['body']) : '$r',
    ],
  );
}
