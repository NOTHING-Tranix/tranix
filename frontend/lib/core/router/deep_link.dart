import 'package:go_router/go_router.dart';

import 'routes.dart';

/// Opens a route from a notification. Tab pages (`/driver`, `/lp/tracking`, …) are switched to with `go`, never
/// pushed: pushing a tab path builds a second copy of the tab shell (duplicate keys → blank page). Unknown routes
/// are ignored so an old app never opens an error page from a newer server.
void openDeepLink(GoRouter router, String route) {
  final uri = Uri.tryParse(route);
  if (uri == null || !route.startsWith('/')) return;
  final isTab = RoleTabs.byShell.values.any((tabs) => tabs.any((t) => t.path == uri.path));
  if (isTab) {
    router.go(route);
    return;
  }
  if (router.configuration.findMatch(uri).isError) return;
  router.push(route);
}
