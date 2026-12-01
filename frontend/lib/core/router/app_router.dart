import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_screens.dart';
import '../../features/auth/presentation/placeholder_auth_screens.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/profile/presentation/profile_screens.dart';
import '../../features/profile/presentation/verification_screens.dart';
import '../../features/driver/driver_feature.dart';
import '../../features/notifications/notifications_feature.dart';
import '../../features/wallet/wallet_feature.dart';
import '../../features/trust_score/trust_feature.dart';
import '../../features/shipper/wishlist_feature.dart';
import '../../features/receiver/receiver_feature.dart';
import '../../features/support/support_feature.dart';
import '../../shared/models/enums.dart';
import '../../features/shipper/presentation/shipper_screens.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/shared_shell/role_shell.dart';
import '../../features/shared_shell/tab_screens.dart';
import '../session/session_controller.dart';
import 'routes.dart';

/// Decides where a location should go for the current session (pure, unit-tested).
String? redirectFor(SessionState session, String location) {
  // Privacy policy and terms are readable signed in or out (A-1101), e.g. from the sign-up consent.
  if (location.startsWith('/legal/') && session is! SessionUnknown) return null;
  switch (session) {
    case SessionUnknown():
    case SessionError():
      return location == Routes.splash ? null : Routes.splash;
    case SignedOut():
      if (Routes.public.contains(location) && location != Routes.splash) return null;
      return Routes.welcome;
    case SignedIn(:final me):
      final home = Routes.homeFor(me.role);
      if (Routes.public.contains(location)) return home;
      if (home == Routes.unsupported) return location == Routes.unsupported ? null : Routes.unsupported;
      // Notification deep links use the shipper path; receivers open their own load screen (A-903).
      if (me.role == Role.receiver && RegExp(r'^/loads/[^/]+$').hasMatch(location)) return '/receiver$location';
      // Stay inside the own role's shell (e.g. a driver can't open /lp).
      for (final shell in RoleTabs.byShell.keys) {
        if (Routes.isInShell(location, shell) && shell != home) return home;
      }
      if (!Routes.allows(me.role, location)) return home;
      return null;
  }
}

/// Bridges Riverpod session changes to go_router's refreshListenable.
class _SessionListenable extends ChangeNotifier {
  void notify() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _SessionListenable();
  // Re-run redirects only when the sign-in state or role changes. A profile refresh (new `Me`) must not, or the
  // router rebuilds its pages and back from a pushed page (e.g. Verification) lands on home.
  ref.listen(sessionProvider, (prev, next) {
    final prevRole = prev is SignedIn ? prev.me.role : null;
    final nextRole = next is SignedIn ? next.me.role : null;
    if (prev.runtimeType != next.runtimeType || prevRole != nextRole) refresh.notify();
  });
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(ref.read(sessionProvider), state.matchedLocation),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: Routes.signUp, builder: (_, s) => SignUpScreen(initialMobile: s.extra as String?)),
      GoRoute(path: Routes.signUpOtp, builder: (_, _) => const OtpScreen(signUp: true)),
      GoRoute(path: Routes.signIn, builder: (_, s) => SignInScreen(initialMobile: s.extra as String?)),
      GoRoute(path: Routes.signInOtp, builder: (_, _) => const OtpScreen()),
      GoRoute(path: Routes.unsupported, builder: (_, _) => const UnsupportedRoleScreen()),
      GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen()),
      GoRoute(path: Routes.profileEdit, builder: (_, _) => const EditBasicsScreen()),
      GoRoute(path: Routes.profileRole, builder: (_, _) => const RoleProfileScreen()),
      GoRoute(
        path: Routes.profileDocument,
        builder: (_, s) => DocumentFormScreen(
          type: documentTypeFromWire(s.uri.queryParameters['type']),
          replaceId: s.uri.queryParameters['replace'],
          kind: docKindFromWire(s.uri.queryParameters['kind']),
          truck: s.uri.queryParameters['truck'] == '1',
          orgTruckId: s.uri.queryParameters['orgTruck'],
        ),
      ),
      GoRoute(path: Routes.profileMobile, builder: (_, _) => const ChangeMobileScreen()),
      GoRoute(path: Routes.verification, builder: (_, _) => const VerificationScreen()),
      GoRoute(path: Routes.verificationReview, builder: (_, _) => const VerificationReviewScreen()),
      GoRoute(path: Routes.wallet, builder: (_, _) => const WalletScreen()),
      GoRoute(path: Routes.trustScore, builder: (_, _) => const TrustScoreScreen()),
      GoRoute(path: Routes.wishlist, builder: (_, _) => const WishlistScreen()),
      GoRoute(path: Routes.support, builder: (_, _) => const SupportScreen()),
      GoRoute(path: '/support/:id', builder: (_, s) => TicketScreen(id: s.pathParameters['id']!)),
      GoRoute(path: '/legal/:doc', builder: (_, s) => LegalScreen(doc: s.pathParameters['doc']!)),
      GoRoute(path: Routes.notifications, builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: Routes.driverTruckForm, builder: (_, _) => const TruckFormScreen()),
      GoRoute(path: Routes.driverLocker, builder: (_, _) => const LockerScreen()),
      GoRoute(path: Routes.postLoad, builder: (_, _) => const PostLoadScreen()),
      GoRoute(path: Routes.postLoadReview, builder: (_, _) => const ReviewLoadScreen()),
      GoRoute(path: '/loads/:id', builder: (_, s) => LoadDetailScreen(id: s.pathParameters['id']!)),
      GoRoute(path: '/receiver/loads/:id', builder: (_, s) => ReceiverLoadScreen(id: s.pathParameters['id']!)),
      for (final entry in RoleTabs.byShell.entries) _shell(entry.value),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellRoute _shell(List<ShellTab> tabs) {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) => RoleShell(tabs: tabs, navigationShell: navigationShell),
    branches: [
      for (final tab in tabs)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: tab.path,
              builder: (context, state) => tabScreenFor(tab),
            ),
          ],
        ),
    ],
  );
}

@visibleForTesting
List<RouteBase> debugShellRoutes() => [for (final t in RoleTabs.byShell.values) _shell(t)];
