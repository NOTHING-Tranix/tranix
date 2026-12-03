import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/refresh.dart';
import '../../../core/session/session_controller.dart';
import '../../../shared/models/models.dart';
import '../data/profile_api.dart';

/// Fresh `GET /me`; also updates the session's cached Me.
final meProvider = FutureProvider.autoDispose<Me>((ref) async {
  final me = await ref.watchApi(profileApiProvider).me();
  ref.read(sessionProvider.notifier).updateMe(me);
  return me;
});

final verificationProvider = FutureProvider.autoDispose<VerificationInfo>(
  (ref) => ref.watchApi(profileApiProvider).verification(),
);

final addressProvider = FutureProvider.autoDispose<Address?>((ref) => ref.watchApi(profileApiProvider).address());

final roleProfileProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watchApi(profileApiProvider).roleProfile(),
);

/// Refreshes everything the profile screens show after a change.
void refreshProfile(WidgetRef ref) {
  ref.invalidate(meProvider);
  ref.invalidate(verificationProvider);
}
