// Regression tests for the High findings of the 29 Nov 2026 frontend audit (docs/frontend-audit-2026-11-29.html).
import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart' show FilledButton, Key;
import 'package:tranix_app/core/config/app_config.dart';
import 'package:tranix_app/core/widgets/widgets.dart' show PrimaryButton;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tranix_app/app.dart';
import 'package:tranix_app/core/errors/app_exception.dart';
import 'package:tranix_app/core/router/app_router.dart';
import 'package:tranix_app/core/router/routes.dart';
import 'package:tranix_app/core/session/session_controller.dart';
import 'package:tranix_app/features/driver/trip_feature.dart';
import 'package:tranix_app/features/payments/payments_feature.dart';
import 'package:tranix_app/features/shipper/application/post_load_draft.dart';
import 'package:tranix_app/shared/models/models.dart';

import 'helpers.dart';

Me _me(Role role) => Me(id: '1', name: 'N', mobile: '9876543210', role: role);

void main() {
  group('SC1: standalone pages are limited to their roles', () {
    test('drivers, receivers and organisations cannot open shipper pages', () {
      for (final role in [Role.driver, Role.receiver, Role.organization]) {
        final s = SignedIn(_me(role));
        final home = Routes.homeFor(role);
        expect(redirectFor(s, Routes.postLoad), home, reason: '$role /post');
        expect(redirectFor(s, Routes.postLoadReview), home, reason: '$role /post/review');
        expect(redirectFor(s, Routes.wishlist), home, reason: '$role /wishlist');
      }
      expect(redirectFor(SignedIn(_me(Role.driver)), '/loads/abc'), Routes.driver);
      expect(redirectFor(SignedIn(_me(Role.organization)), '/loads/abc'), Routes.org);
    });

    test('shipper-side roles keep their pages; only drivers open truck and locker', () {
      for (final role in [Role.loadProvider, Role.farmerNetwork]) {
        final s = SignedIn(_me(role));
        expect(redirectFor(s, Routes.postLoad), isNull);
        expect(redirectFor(s, Routes.wishlist), isNull);
        expect(redirectFor(s, '/loads/abc'), isNull);
        expect(redirectFor(s, Routes.driverTruckForm), Routes.homeFor(role));
      }
      final driver = SignedIn(_me(Role.driver));
      expect(redirectFor(driver, Routes.driverTruckForm), isNull);
      expect(redirectFor(driver, Routes.driverLocker), isNull);
      expect(redirectFor(driver, Routes.wallet), isNull); // shared pages stay open
      // Receivers still get their own load screen for shipper-path links (A-903).
      expect(redirectFor(SignedIn(_me(Role.receiver)), '/loads/abc'), '/receiver/loads/abc');
    });
  });

  test('PY1: only the freight payer may mark a payment as paid', () {
    expect(isFreightPayer(SignedIn(_me(Role.loadProvider)), FreightPayer.shipper), isTrue);
    expect(isFreightPayer(SignedIn(_me(Role.farmerNetwork)), FreightPayer.shipper), isTrue);
    expect(isFreightPayer(SignedIn(_me(Role.receiver)), FreightPayer.shipper), isFalse);
    expect(isFreightPayer(SignedIn(_me(Role.receiver)), FreightPayer.receiver), isTrue);
    expect(isFreightPayer(SignedIn(_me(Role.loadProvider)), FreightPayer.receiver), isFalse);
    expect(isFreightPayer(SignedIn(_me(Role.driver)), FreightPayer.shipper), isFalse);
    expect(isFreightPayer(const SignedOut(), FreightPayer.shipper), isFalse);
  });

  group('DR1: no GPS fix never reports the pin as the driver position', () {
    const pin = GeoPoint(lat: 13.06, lng: 80.19);
    Future<GeoPoint> fail() async => throw Exception('location off');

    test('outside mock mode a missing fix is an error', () async {
      await expectLater(
        currentPositionOr(pin, mock: false, read: fail),
        throwsA(isA<AppException>().having((e) => e.code, 'code', 'LOCATION_UNAVAILABLE')),
      );
    });

    test('mock mode (emulator/tests) still falls back to the pin', () async {
      expect(await currentPositionOr(pin, mock: true, read: fail), pin);
    });

    test('a real fix is returned as is', () async {
      const here = GeoPoint(lat: 12.9, lng: 80.0);
      expect(await currentPositionOr(pin, mock: false, read: () async => here), here);
    });
  });

  test('LP2: editing a load keeps the farmer and the chosen wish-list entries', () async {
    final json = Map<String, dynamic>.from(await fixtureJson('load_detail.json') as Map)
      ..['audience'] = 'WISHLIST_FIRST'
      ..['postedForFarmerId'] = 'farmer-7'
      ..['wishlistEntryIds'] = ['w1', 'w3'];
    final draft = LoadDraft.fromDetail(LoadDetail.fromJson(json));
    expect(draft.postedForFarmerId, 'farmer-7');
    expect(draft.wishlistEntryIds, ['w1', 'w3']);
    final body = draft.toCreate();
    expect(body.postedForFarmerId, 'farmer-7');
    expect(body.wishlistEntryIds, ['w1', 'w3']);
  });

  testWidgets('LP1: a decimal amount on review shows an error instead of crashing', (tester) async {
    await tester.pumpWidget(ProviderScope(overrides: await mockAppOverrides(), child: const TranixApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open as Load Provider'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(TranixApp)));
    container.read(loadDraftProvider.notifier).replace(LoadDraft(
          date: DateTime.now().add(const Duration(days: 1)),
          pickup: const Place(lat: 10.48, lng: 77.74, address: 'Gandhi Market, Oddanchatram'),
          drop: const Place(lat: 13.06, lng: 80.19, address: 'Koyambedu Market, Chennai'),
          senderName: 'Murugan',
          senderMobile: '9876543210',
          goodsType: 'Vegetables',
          quantity: '120',
          weight: '3.6',
          receiverName: 'Selvi',
          receiverMobile: '9123456780',
          amount: '1500.50',
        ));
    unawaited(container.read(routerProvider).push(Routes.postLoadReview));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Post load'), 200);
    await tester.tap(find.text('Post load'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
    expect(container.read(loadDraftProvider).amount, '1500.50'); // draft kept for fixing
  });

  test('SC2: a prod build refuses a cleartext API URL', () {
    expect(() => const AppConfig(apiBaseUrl: 'http://api.example.com', useMock: false, env: AppEnv.prod).checkSecure(),
        throwsStateError);
    const AppConfig(apiBaseUrl: 'https://api.example.com', useMock: false, env: AppEnv.prod).checkSecure();
    const AppConfig(apiBaseUrl: 'http://10.0.2.2:8080', useMock: false, env: AppEnv.dev).checkSecure();
  });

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

  testWidgets('AU1: the OTP page without a pending request returns to sign-in', (tester) async {
    await tester.pumpWidget(ProviderScope(overrides: await mockAppOverrides(), child: const TranixApp()));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(TranixApp)));
    container.read(routerProvider).go(Routes.signInOtp);
    await tester.pumpAndSettle();
    expect(container.read(routerProvider).routerDelegate.currentConfiguration.uri.path, Routes.signIn);
  });

  testWidgets('FN1: land acres rejects more than 2 decimals', (tester) async {
    await openAs(tester, 'Farmer Network');
    await tester.tap(find.text('Farmers').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add farmer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('f-name')), 'Murthy P');
    await tester.enterText(find.byKey(const Key('f-mobile')), '9811100003');
    await tester.enterText(find.byKey(const Key('f-village')), 'Palani');
    await tester.enterText(find.byKey(const Key('f-land')), '1.234');
    await tester.tap(find.byKey(const Key('f-consent')));
    await tester.pumpAndSettle();
    // The field formatter stops a third decimal being typed at all.
    expect(find.text('1.234'), findsNothing);
  });

  testWidgets('DR4: a revision of ₹0 or without a reason can\'t be sent', (tester) async {
    await openAs(tester, 'Driver');
    await tester.tap(find.text('Current trip').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('request-amount')), 200);
    await tester.ensureVisible(find.byKey(const Key('request-amount')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('request-amount')));
    await tester.pumpAndSettle();
    FilledButton send() => tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Send'));
    expect(send().onPressed, isNull);
    await tester.enterText(find.byKey(const Key('rev-amount')), '0');
    await tester.enterText(find.byKey(const Key('rev-reason')), 'Toll');
    await tester.pumpAndSettle();
    expect(send().onPressed, isNull);
    await tester.enterText(find.byKey(const Key('rev-amount')), '19500');
    await tester.pumpAndSettle();
    expect(send().onPressed, isNotNull);
  });

  testWidgets('PR5: a driving licence needs its number and expiry', (tester) async {
    final container = await openAs(tester, 'Driver');
    unawaited(container.read(routerProvider).push('${Routes.profileDocument}?type=DRIVING_LICENCE'));
    await tester.pumpAndSettle();
    final save = find.widgetWithText(PrimaryButton, 'Save');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsWidgets);
    expect(find.byKey(const Key('doc-number')), findsOneWidget);
  });

  testWidgets('PR1: an expired licence date still opens the MM/YYYY picker', (tester) async {
    final expired = DateTime.now().subtract(const Duration(days: 40));
    final ymd = '${expired.year}-${expired.month.toString().padLeft(2, '0')}-${expired.day.toString().padLeft(2, '0')}';
    final overrides = await mockAppOverrides(patch: {
      'role_profile.json': jsonEncode({
        'licenceNumber': 'TN0120200001234',
        'licenceValidUntil': ymd,
        'vehicleClasses': ['HGMV'],
      }),
    });
    await tester.pumpWidget(ProviderScope(overrides: overrides, child: const TranixApp()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Open as Driver'), 200);
    await tester.tap(find.text('Open as Driver'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(TranixApp)));
    unawaited(container.read(routerProvider).push(Routes.profileRole));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Licence valid until *'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Licence valid until *'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('month-12')), findsOneWidget);
    await tester.tap(find.byKey(const Key('month-3')));
    await tester.tap(find.byKey(const Key('month-year-ok')));
    await tester.pumpAndSettle();
    expect(find.text('03/${expired.year}'), findsOneWidget);
  });
}
