import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../core/session/session_controller.dart';
import '../../shared/models/models.dart';

/// Item 11: a welcome card at the top of each role's home that says what this part of Tranix is for.
/// Closing it hides it on this phone for that role.
class ModuleWelcomeBanner extends ConsumerStatefulWidget {
  const ModuleWelcomeBanner({super.key});

  @override
  ConsumerState<ModuleWelcomeBanner> createState() => _ModuleWelcomeBannerState();
}

class _ModuleWelcomeBannerState extends ConsumerState<ModuleWelcomeBanner> {
  static String _key(Role r) => 'tranix.welcome_dismissed.${r.name}';

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    if (session is! SignedIn) return const SizedBox.shrink();
    final role = session.me.role;
    final prefs = ref.watch(sharedPreferencesProvider);
    if (prefs.getBool(_key(role)) ?? false) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final (title, body, points) = welcomeTextFor(l, role, session.me.name);
    if (title.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      key: const Key('welcome-banner'),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [scheme.primary, Color.lerp(scheme.primary, scheme.tertiary, 0.6)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(_icon(role), color: scheme.onPrimary),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: text.titleMedium?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.w700))),
            IconButton(
              key: const Key('welcome-close'),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: Icon(Icons.close, color: scheme.onPrimary),
              onPressed: () async {
                await prefs.setBool(_key(role), true);
                if (mounted) setState(() {});
              },
            ),
          ]),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(body, style: text.bodyMedium?.copyWith(color: scheme.onPrimary)),
          ),
          const SizedBox(height: 8),
          for (final p in points)
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.check_circle, size: 18, color: scheme.onPrimary),
                const SizedBox(width: 8),
                Expanded(child: Text(p, style: text.bodySmall?.copyWith(color: scheme.onPrimary))),
              ]),
            ),
        ],
      ),
    );
  }

  static IconData _icon(Role r) => switch (r) {
        Role.driver => Icons.local_shipping,
        Role.organization => Icons.business,
        Role.farmerNetwork => Icons.agriculture,
        Role.receiver => Icons.inventory_2,
        _ => Icons.waving_hand,
      };
}

/// (title, purpose, three things you can do here) for a role's home.
(String, String, List<String>) welcomeTextFor(AppLocalizations l, Role role, String name) => switch (role) {
      Role.loadProvider => (l.welcomeLpTitle(name), l.welcomeLpBody, [l.welcomeLp1, l.welcomeLp2, l.welcomeLp3]),
      Role.farmerNetwork => (l.welcomeFnTitle(name), l.welcomeFnBody, [l.welcomeFn1, l.welcomeFn2, l.welcomeFn3]),
      Role.driver => (l.welcomeDriverTitle(name), l.welcomeDriverBody, [l.welcomeDriver1, l.welcomeDriver2, l.welcomeDriver3]),
      Role.organization => (l.welcomeOrgTitle(name), l.welcomeOrgBody, [l.welcomeOrg1, l.welcomeOrg2, l.welcomeOrg3]),
      Role.receiver => (l.welcomeReceiverTitle(name), l.welcomeReceiverBody, [l.welcomeReceiver1, l.welcomeReceiver2, l.welcomeReceiver3]),
      _ => ('', '', const <String>[]),
    };
