import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/buses_repository.dart';

final busCitiesProvider = FutureProvider.autoDispose<List<String>>(
  (ref) async => (await ref.watch(busesRepositoryProvider).busCities()).data,
);
