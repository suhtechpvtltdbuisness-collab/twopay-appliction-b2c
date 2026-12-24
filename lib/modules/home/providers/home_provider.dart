import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/home_repository.dart';
import '../../../core/models/offer.dart';

final offersProvider = FutureProvider.autoDispose<List<Offer>>((ref) async => (await ref.watch(homeRepositoryProvider).offers()).data);
final destinationsProvider = FutureProvider.autoDispose<List<String>>(
  (ref) async => (await ref.watch(homeRepositoryProvider).destinations()).data,
);
