import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/refresh.dart';
import '../../core/router/routes.dart';
import '../../core/session/session_controller.dart';
import '../../shared/models/enums.dart';
import '../../core/widgets/widgets.dart';
import '../notifications/notifications_feature.dart';
import '../trust_score/trust_feature.dart';

/// Bottom-navigation scaffold of a role (`StatefulShellRoute`), with the offline banner on top.
/// Keeps data fresh while the app stays open (back from another app, tab switch) and asks for a second back press
/// before leaving the app from the home tab.
class RoleShell extends ConsumerStatefulWidget {
  const RoleShell({super.key, required this.tabs, required this.navigationShell});

  final List<ShellTab> tabs;
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends ConsumerState<RoleShell> {
  late final AppLifecycleListener _lifecycle;
  DateTime? _lastBack;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => refreshApp(ref, minGap: const Duration(seconds: 15)),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onTab(int i) {
    final shell = widget.navigationShell;
    shell.goBranch(i, initialLocation: i == shell.currentIndex);
    refreshApp(ref, minGap: const Duration(seconds: 10));
  }

  void _onBack(bool didPop, Object? _) {
    if (didPop) return;
    final shell = widget.navigationShell;
    if (shell.currentIndex != 0) {
      shell.goBranch(0);
      return;
    }
    final now = DateTime.now();
    if (_lastBack != null && now.difference(_lastBack!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        key: const Key('press-back-again'),
        content: Text(AppLocalizations.of(context).pressBackAgainToExit),
        duration: const Duration(seconds: 2),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shell = widget.navigationShell;
    // Unread badge on the Notifications tab (only roles that have that tab).
    final unread = widget.tabs.any((t) => t.label == TabLabel.notifications)
        ? (ref.watch(notificationSummaryProvider).value?.unreadByTab.values.fold<int>(0, (a, b) => a + b) ?? 0)
        : 0;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _onBack,
      child: Scaffold(
        body: Column(
          children: [
            const OfflineBanner(),
            const _ProfileBanner(),
            const _RatingPrompt(),
            Expanded(child: shell),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _onTab,
          destinations: [
            for (final tab in widget.tabs)
              NavigationDestination(
                icon: tab.label == TabLabel.notifications
                    ? Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: Icon(tabIcon(tab.label)))
                    : Icon(tabIcon(tab.label)),
                label: tabLabel(l, tab.label),
              ),
          ],
        ),
      ),
    );
  }
}

String tabLabel(AppLocalizations l, TabLabel label) => switch (label) {
      TabLabel.home => l.navHome,
      TabLabel.tracking => l.navTracking,
      TabLabel.history => l.navHistory,
      TabLabel.wishlist => l.navWishlist,
      TabLabel.profile => l.navProfile,
      TabLabel.farmers => l.navFarmers,
      TabLabel.suggestions => l.navSuggestions,
      TabLabel.currentTrip => l.navCurrentTrip,
      TabLabel.dashboard => l.navDashboard,
      TabLabel.trucks => l.navTrucks,
      TabLabel.drivers => l.navDrivers,
      TabLabel.trips => l.navTrips,
      TabLabel.loads => l.navIncoming,
      TabLabel.notifications => l.navNotifications,
      TabLabel.loadHistory => l.navLoadHistory,
    };

IconData tabIcon(TabLabel label) => switch (label) {
      TabLabel.home => Icons.home_outlined,
      TabLabel.tracking => Icons.local_shipping_outlined,
      TabLabel.history => Icons.history,
      TabLabel.wishlist => Icons.favorite_border,
      TabLabel.profile => Icons.person_outline,
      TabLabel.farmers => Icons.agriculture_outlined,
      TabLabel.suggestions => Icons.list_alt,
      TabLabel.currentTrip => Icons.route_outlined,
      TabLabel.dashboard => Icons.dashboard_outlined,
      TabLabel.trucks => Icons.fire_truck_outlined,
      TabLabel.drivers => Icons.badge_outlined,
      TabLabel.trips => Icons.map_outlined,
      TabLabel.loads => Icons.inventory_2_outlined,
      TabLabel.notifications => Icons.notifications_none,
      TabLabel.loadHistory => Icons.history,
    };

/// "Complete your profile to start" until the account is VERIFIED (S-03 → role shell).
class _ProfileBanner extends ConsumerWidget {
  const _ProfileBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session is! SignedIn || session.me.verificationStatus == VerificationStatus.verified) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.secondaryContainer,
      child: SafeArea(
        bottom: false,
        child: ListTile(
          dense: true,
          leading: Icon(Icons.badge_outlined, color: scheme.onSecondaryContainer),
          title: Text(
            AppLocalizations.of(context).completeProfileBanner,
            style: TextStyle(color: scheme.onSecondaryContainer),
          ),
        ),
      ),
    );
  }
}

/// A-601: on app open, shows the pending-rating pop-ups once per shell launch.
class _RatingPrompt extends ConsumerStatefulWidget {
  const _RatingPrompt();

  @override
  ConsumerState<_RatingPrompt> createState() => _RatingPromptState();
}

class _RatingPromptState extends ConsumerState<_RatingPrompt> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    if (!_shown && session is SignedIn && session.me.pendingRatingsCount > 0) {
      _shown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showPendingRatings(context, ref);
      });
    }
    return const SizedBox.shrink();
  }
}
