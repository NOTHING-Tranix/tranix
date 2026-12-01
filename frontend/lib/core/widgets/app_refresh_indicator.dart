import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../refresh.dart';

/// Pull-to-refresh that also refreshes the cached profile (wallet balance, verification status) and every
/// visible screen, then runs the screen's own [onRefresh].
class AppRefreshIndicator extends ConsumerWidget {
  const AppRefreshIndicator({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([refreshApp(ref), onRefresh()]);
      },
      child: child,
    );
  }
}
