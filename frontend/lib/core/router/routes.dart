import '../../shared/models/enums.dart';

/// Route paths (docs/screens.md). Use these constants, never string literals in widgets.
abstract final class Routes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const signUp = '/sign-up';
  static const signIn = '/sign-in';
  static const signUpOtp = '/sign-up/otp';
  static const signInOtp = '/sign-in/otp';
  static const unsupported = '/unsupported';
  static const profile = '/profile';
  static const profileEdit = '/profile/edit';
  static const profileRole = '/profile/role';
  static const profileDocument = '/profile/document';
  static const profileMobile = '/profile/mobile';
  static const verification = '/verification';
  static const verificationReview = '/verification/review';
  static const wallet = '/wallet';
  static const trustScore = '/trust-score';
  static const wishlist = '/wishlist';
  static const support = '/support';
  static String ticket(String id) => '/support/$id';
  static String legal(String doc) => '/legal/$doc';
  static const notifications = '/notifications';
  static const postLoad = '/post';
  static const postLoadReview = '/post/review';
  static String loadDetail(String id) => '/loads/$id';
  static String receiverLoad(String id) => '/receiver/loads/$id';
  static const driverTruckForm = '/truck';
  static const driverLocker = '/locker';

  static const lp = '/lp';
  static const fn = '/fn';
  static const driver = '/driver';
  static const org = '/org';
  static const receiver = '/receiver';

  /// Pages reachable without signing in.
  static const public = {splash, welcome, signUp, signIn, signUpOtp, signInOtp};

  /// Home of each role's shell; ADMIN has no Android app (D-15).
  static String homeFor(Role role) => switch (role) {
        Role.loadProvider => lp,
        Role.farmerNetwork => fn,
        Role.driver => driver,
        Role.organization => org,
        Role.receiver => receiver,
        Role.admin || Role.unknown => unsupported,
      };

  static bool isInShell(String location, String shell) =>
      location == shell || location.startsWith('$shell/');

  static final _loadDetailPath = RegExp(r'^/loads/[^/]+$');

  /// Standalone (non-shell) pages that belong to some roles only (audit SC1); any other page is open to all
  /// signed-in roles. The server still enforces access — this keeps users out of screens that can't work for them.
  static bool allows(Role role, String location) {
    final shipperSide = role == Role.loadProvider || role == Role.farmerNetwork;
    if (location == wallet) return role != Role.receiver; // receivers have no wallet (D-25)
    if (location == postLoad || location == postLoadReview || location == wishlist || _loadDetailPath.hasMatch(location)) {
      return shipperSide;
    }
    if (location == driverTruckForm || location == driverLocker) return role == Role.driver;
    return true;
  }
}

/// One bottom-navigation tab of a role shell.
class ShellTab {
  const ShellTab(this.path, this.label);

  final String path;

  /// Key resolved through AppLocalizations in the shell scaffold.
  final TabLabel label;
}

enum TabLabel { home, tracking, history, wishlist, profile, farmers, suggestions, currentTrip, dashboard, trucks, drivers, trips, loads, notifications, loadHistory }

/// Bottom navigation per role (docs/screens.md headings).
abstract final class RoleTabs {
  static const lp = [
    ShellTab(Routes.lp, TabLabel.home),
    ShellTab('${Routes.lp}/tracking', TabLabel.tracking),
    ShellTab('${Routes.lp}/history', TabLabel.loadHistory),
    ShellTab('${Routes.lp}/wishlist', TabLabel.wishlist),
    ShellTab('${Routes.lp}/profile', TabLabel.profile),
  ];
  /// Wish list replaces the Profile tab (UI report); Profile opens from the avatar in the app bar.
  static const fn = [
    ShellTab(Routes.fn, TabLabel.home),
    ShellTab('${Routes.fn}/farmers', TabLabel.farmers),
    ShellTab('${Routes.fn}/tracking', TabLabel.tracking),
    ShellTab('${Routes.fn}/history', TabLabel.loadHistory),
    ShellTab('${Routes.fn}/wishlist', TabLabel.wishlist),
  ];
  static const driver = [
    ShellTab(Routes.driver, TabLabel.home),
    ShellTab('${Routes.driver}/suggestions', TabLabel.suggestions),
    ShellTab('${Routes.driver}/trip', TabLabel.currentTrip),
    ShellTab('${Routes.driver}/history', TabLabel.history),
    ShellTab('${Routes.driver}/profile', TabLabel.profile),
  ];
  static const org = [
    ShellTab(Routes.org, TabLabel.dashboard),
    ShellTab('${Routes.org}/trucks', TabLabel.trucks),
    ShellTab('${Routes.org}/drivers', TabLabel.drivers),
    ShellTab('${Routes.org}/trips', TabLabel.trips),
    ShellTab('${Routes.org}/profile', TabLabel.profile),
  ];
  static const receiver = [
    ShellTab(Routes.receiver, TabLabel.loads),
    ShellTab('${Routes.receiver}/history', TabLabel.loadHistory),
    ShellTab('${Routes.receiver}/notifications', TabLabel.notifications),
    ShellTab('${Routes.receiver}/profile', TabLabel.profile),
  ];

  static const byShell = <String, List<ShellTab>>{
    Routes.lp: lp,
    Routes.fn: fn,
    Routes.driver: driver,
    Routes.org: org,
    Routes.receiver: receiver,
  };
}
