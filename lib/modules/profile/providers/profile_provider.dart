import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/repository/auth_repository.dart';
import '../repository/profile_repository.dart';
import '../../auth/models/user.dart';
import '../models/saved_passenger.dart';

// Account data is auto-disposed, so it reloads on the next visit and never
// outlives the screens of the user who loaded it.
final profileProvider = FutureProvider.autoDispose<User>((ref) async => (await ref.watch(authRepositoryProvider).me()).data);

final savedPassengersProvider = FutureProvider.autoDispose<List<SavedPassenger>>(
  (ref) async => (await ref.watch(profileRepositoryProvider).passengers()).data,
);
