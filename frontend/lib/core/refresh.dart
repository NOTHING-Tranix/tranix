import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'session/session_controller.dart';

/// App-wide "data may be stale" tick. Every screen data provider watches it (via [RefreshRef.watchApi]), so a
/// bump re-fetches whatever is on screen — after returning to the app, switching tabs, a push or pull-to-refresh —
/// without leaving and reopening the app. Hidden auto-dispose providers are not fetched.
class AppRefresh extends Notifier<int> {
  DateTime? _last;

  @override
  int build() => 0;

  /// Re-fetch now. With [minGap], skips if the last bump was more recent (tab switches, app resume).
  bool bump({Duration minGap = Duration.zero}) {
    final now = DateTime.now();
    if (_last != null && now.difference(_last!) < minGap) return false;
    _last = now;
    state++;
    return true;
  }
}

final appRefreshProvider = NotifierProvider<AppRefresh, int>(AppRefresh.new);

extension RefreshRef on Ref {
  /// `watch` for an API provider inside a data provider, re-running on every [appRefreshProvider] bump.
  T watchApi<T>(ProviderListenable<T> api) {
    watch(appRefreshProvider);
    return watch(api);
  }
}

/// Refreshes the cached `Me` (wallet balance, verification, badges) and every visible screen.
Future<void> refreshApp(WidgetRef ref, {Duration minGap = Duration.zero}) async {
  if (!ref.read(appRefreshProvider.notifier).bump(minGap: minGap)) return;
  await ref.read(sessionProvider.notifier).refreshMe();
}
