import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Key;
import 'package:tranix_app/app.dart';
import 'package:tranix_app/core/refresh.dart';
import 'package:tranix_app/core/router/app_router.dart';
import 'package:tranix_app/core/router/deep_link.dart';
import 'package:tranix_app/core/router/routes.dart';
import 'package:tranix_app/features/profile/presentation/verification_screens.dart';

import 'helpers.dart';

void main() {
  Future<ProviderContainer> openAs(WidgetTester tester, String role) async {
    await tester.pumpWidget(ProviderScope(overrides: await mockAppOverrides(), child: const TranixApp()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Open as $role'), 200);
    await tester.ensureVisible(find.text('Open as $role'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open as $role'));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(TranixApp)));
  }

  testWidgets('item 10: back on the home tab asks for a second press instead of leaving', (tester) async {
    await openAs(tester, 'Load Provider');
    await tester.tap(find.text('Load History').last);
    await tester.pumpAndSettle();
    // back from another tab returns to home first
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Post a New Load'), findsOneWidget);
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
    expect(find.text('Post a New Load'), findsOneWidget);
    unawaited(Future<void>.value());
  });

  Future<ProviderContainer> openWith(WidgetTester tester, String role, Map<String, String> patch) async {
    await tester.pumpWidget(ProviderScope(overrides: await mockAppOverrides(patch: patch), child: const TranixApp()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Open as $role'), 200);
    await tester.ensureVisible(find.text('Open as $role'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open as $role'));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(TranixApp)));
  }

  testWidgets('item 4: finished steps show 100% and stay editable; photo opens only the photo upload', (tester) async {
    final c = await openAs(tester, 'Load Provider');
    unawaited(c.read(routerProvider).push(Routes.verification));
    await tester.pumpAndSettle();
    expect(find.text('Completed · 100%'), findsWidgets);
    await tester.scrollUntilVisible(find.byKey(const Key('step-edit-PHOTO')), 200);
    await tester.tap(find.byKey(const Key('step-edit-PHOTO')));
    await tester.pumpAndSettle();
    // A saved document opens read-only with Edit; no ID-proof choice on the photo page.
    expect(find.byKey(const Key('doc-type')), findsNothing);
    expect(find.byKey(const Key('doc-requirements')), findsOneWidget);
    await tester.tap(find.byKey(const Key('doc-edit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('saved-file')), findsOneWidget);
    expect(find.byKey(const Key('doc-add-file')), findsOneWidget);
    expect(find.text('0 of 1 files'), findsOneWidget);
    // remove the saved file → save asks for a new one
    await tester.tap(find.descendant(of: find.byKey(const Key('saved-file')), matching: find.byTooltip('Remove')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('saved-file')), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const Key('doc-save')), 200);
    await tester.tap(find.byKey(const Key('doc-save')));
    await tester.pumpAndSettle();
    expect(find.text('Remove the old file and add the new one, then save.'), findsOneWidget);
  });

  testWidgets('item 4: review & submit is on the verification page and shows every detail first', (tester) async {
    final verification = jsonDecode(File('assets/mock/verification.json').readAsStringSync()) as Map<String, dynamic>;
    verification['status'] = 'NOT_SUBMITTED';
    final c = await openWith(tester, 'Load Provider', {'verification.json': jsonEncode(verification)});
    unawaited(c.read(routerProvider).push(Routes.verification));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('review-submit')), 200);
    await tester.ensureVisible(find.byKey(const Key('review-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('review-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Check your details'), findsOneWidget);
    expect(find.text('Murugan Traders'), findsWidgets);
    await tester.scrollUntilVisible(find.byKey(const Key('confirm-details')), 200);
    await tester.tap(find.byKey(const Key('confirm-details')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('submit-verification')));
    await tester.pumpAndSettle();
    expect(find.text('Submitted for verification'), findsOneWidget);
  });

  testWidgets('item 4: the ID proof step offers only PAN, Voter ID and Driving licence', (tester) async {
    final verification = jsonDecode(File('assets/mock/verification.json').readAsStringSync()) as Map<String, dynamic>;
    (verification['documents'] as List).removeWhere((d) => (d as Map)['type'] == 'PAN');
    final c = await openWith(tester, 'Load Provider', {'verification.json': jsonEncode(verification)});
    unawaited(c.read(routerProvider).push(documentRoute(kind: DocKind.idProof)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('doc-type')));
    await tester.pumpAndSettle();
    expect(find.text('PAN card').last, findsOneWidget);
    expect(find.text('Photo'), findsNothing);
    expect(find.text('GST certificate'), findsNothing);
  });

  testWidgets('item 7: receivers have no wallet entry', (tester) async {
    await openAs(tester, 'Receiver');
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Wallet'), findsNothing);
  });

  testWidgets('item 11: each role home starts with a welcome banner that can be closed', (tester) async {
    await tester.pumpWidget(ProviderScope(overrides: await mockAppOverrides(showWelcome: true), child: const TranixApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open as Load Provider'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('welcome-banner')), findsOneWidget);
    await tester.tap(find.byKey(const Key('welcome-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('welcome-banner')), findsNothing);
  });
}
