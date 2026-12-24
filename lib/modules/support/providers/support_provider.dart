import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/support_repository.dart';
import '../models/faq.dart';
import '../models/ticket.dart';

final ticketsProvider = FutureProvider.autoDispose<List<Ticket>>(
  (ref) async => (await ref.watch(supportRepositoryProvider).tickets()).data,
);
final ticketProvider = FutureProvider.autoDispose.family<Ticket, String>(
  (ref, id) async => (await ref.watch(supportRepositoryProvider).ticket(id)).data,
);
final faqsProvider = FutureProvider.autoDispose<List<Faq>>((ref) async => (await ref.watch(supportRepositoryProvider).faqs()).data);
