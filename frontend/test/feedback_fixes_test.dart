import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Key;
import 'package:tranix_app/app.dart';
import 'package:tranix_app/core/refresh.dart';
import 'package:tranix_app/core/router/app_router.dart';
import 'package:tranix_app/core/router/deep_link.dart';
import 'package:tranix_app/core/router/routes.dart';

import 'helpers.dart';

void main() {
  Future<ProviderContainer> openAs(WidgetTester tester, String role) async {
    await tester.pumpWidget(ProviderScope(overrides: await mockAppOverrides(), child: const TranixApp()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Open as $role'), 200);
    await tester.tap(find.text('Open as $role'));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(TranixApp)));
  }

  testWidgets('item 10: back on the home tab asks for a second press instead of leaving', (tester) async {
    await openAs(tester, 'Load Provider');
    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();
    // back from another tab returns to home first
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Post a load'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byKey(const Key('press-back-again')), findsOneWidget);
  });

  testWidgets('item 12: a notification route to a tab switches tabs instead of stacking a second shell', (tester) async {
    final c = await openAs(tester, 'Driver');
    final router = c.read(routerProvider);
    openDeepLink(router, Routes.driver);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    openDeepLink(router, '/no/such/page');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(router.routerDelegate.currentConfiguration.uri.path, Routes.driver);
  });

  testWidgets('item 10: a refresh bump re-fetches the visible screen', (tester) async {
    final c = await openAs(tester, 'Load Provider');
    final before = c.read(appRefreshProvider);
    expect(c.read(appRefreshProvider.notifier).bump(), isTrue);
    expect(c.read(appRefreshProvider.notifier).bump(minGap: const Duration(minutes: 1)), isFalse);
    expect(c.read(appRefreshProvider), before + 1);
    await tester.pumpAndSettle();
    expect(find.text('Post a load'), findsOneWidget);
    unawaited(Future<void>.value());
  });
}
