import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';

/// Display mobile number of the logged-in customer.
final profileMobileProvider = Provider<String>(
  (ref) => ref.watch(authProvider) ?? '',
);
