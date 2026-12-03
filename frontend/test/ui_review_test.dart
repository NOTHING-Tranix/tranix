// UI debugging report: trip stages, delivery confirmation, role navigation and tablet/phone layout.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tranix_app/app.dart';

import 'helpers.dart';

void main() {
  Future<void> open(WidgetTester tester, String role, {Map<String, String> patch = const {}}) async {
    await tester.pumpWidget(ProviderScope(overrides: await mockAppOverrides(patch: patch), child: const TranixApp()));
    await tester.pumpAndSettle();
    final button = find.text('Open as $role');
    await tester.scrollUntilVisible(button, 200);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  for (final (status, stage, button) in [
    ('LOCATION_REACHED', 1, 'Confirm loading completed'),
    ('TRAVELING', 3, 'Reached destination'),
    ('ARRIVED_DESTINATION', 4, 'Confirm delivery completed'),
  ]) {
    testWidgets('current trip at $status highlights stage $stage', (tester) async {
      final trip = File('assets/mock/current_trip.json')
          .readAsStringSync()
          .replaceFirst(RegExp(r'"status"\s*:\s*"[A-Z_]+"'), '"status": "$status"');
      await open(tester, 'Driver', patch: {'current_trip.json': trip});
      await tap(tester, find.text('Current trip').last);
      expect(find.descendant(of: find.byKey(const Key('step')), matching: find.text(button)), findsOneWidget);
      expect(find.byKey(Key('stage-$stage-current'), skipOffstage: false), findsOneWidget);
    });
  }

  testWidgets('farmer network has a wish list tab and its own wording', (tester) async {
    await open(tester, 'Farmer Network');
    expect(find.text('Post a Transport Request'), findsOneWidget);
    expect(find.widgetWithText(NavigationDestination, 'Wish list'), findsOneWidget);
    expect(find.widgetWithText(NavigationDestination, 'Profile'), findsNothing);
  });

  testWidgets('organisation pages open after visiting both tabs with a floating button', (tester) async {
    await open(tester, 'Organization');
    await tap(tester, find.text('Trucks').last);
    await tap(tester, find.text('Drivers').last);
    await tap(tester, find.byTooltip('Notifications'));
    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Mark all read'), findsOneWidget);
  });

  testWidgets('load history lists finished loads and filters them', (tester) async {
    await open(tester, 'Load Provider');
    await tap(tester, find.text('Load History').last);
    expect(find.text('TRX-000126'), findsOneWidget);
    await tap(tester, find.text('Cancelled (1)'));
    expect(find.text('TRX-000126'), findsNothing);
    expect(find.text('TRX-000127'), findsOneWidget);
  });

  // Phone and tablet widths for every tab of every role; overflow would be reported as an exception.
  for (final size in const [Size(360, 740), Size(1024, 768)]) {
    for (final role in ['Load Provider', 'Farmer Network', 'Driver', 'Organization', 'Receiver']) {
      testWidgets('$role tabs fit ${size.width.toInt()} px', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await open(tester, role);
        final tabs = find.byType(NavigationDestination).evaluate().length;
        for (var i = 0; i < tabs; i++) {
          await tester.tap(find.byType(NavigationDestination).at(i));
          await tester.pumpAndSettle();
          final scrollables = find.byType(Scrollable);
          if (scrollables.evaluate().isNotEmpty) {
            await tester.drag(scrollables.first, const Offset(0, -2000), warnIfMissed: false);
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull, reason: '$role tab $i');
        }
      });
    }
  }
}
