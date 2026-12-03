import 'package:flutter/widgets.dart' show ListView;
import 'package:flutter/widgets.dart' show Key, Scrollable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tranix_app/app.dart';

import 'helpers.dart';

void main() {
  Future<void> openAsDriver(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(overrides: await mockAppOverrides(), child: const TranixApp()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Open as Driver'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Open as Driver'));
    await tester.pumpAndSettle();
  }

  testWidgets('A-501: driver home shows invitation, duty switch, truck and expiring documents', (tester) async {
    await openAsDriver(tester);
    expect(find.text('Sri Transports invited you to drive for them'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Off duty'), findsOneWidget);
    expect(find.text('You are currently unavailable for new trip suggestions. Go on duty to receive suitable trips.'), findsOneWidget);
    expect(find.text('1 trip suggestions'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('TN57AB1234'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Available'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Insurance'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Insurance'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('duty')), -200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('duty')));
    await tester.pumpAndSettle();
  });

  testWidgets('A-502: own truck form is prefilled with documents; locker lists documents', (tester) async {
    await openAsDriver(tester);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('My vehicle'), 200, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('My vehicle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My vehicle'));
    await tester.pumpAndSettle();
    expect(find.text('TN57AB1234'), findsOneWidget);
    expect(find.text('Truck documents'), findsOneWidget);
    expect(find.text('RC book'), findsOneWidget);
  });

  testWidgets('A-503: suggestions show area-only cards; accept asks to confirm then opens the trip', (tester) async {
    await openAsDriver(tester);
    await tester.tap(find.text('Suggestions').last);
    await tester.pumpAndSettle();
    expect(find.text('Theni → Coimbatore'), findsOneWidget);
    expect(find.text('Preferred by this shipper'), findsOneWidget);
    expect(find.textContaining('min to pickup'), findsOneWidget);
    await tester.ensureVisible(find.text('Accept trip').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept trip').last);
    await tester.pumpAndSettle();
    expect(find.text('Accept this trip?'), findsOneWidget);
    expect(find.textContaining('Trip charge ₹50 is deducted now'), findsOneWidget);
    await tester.tap(find.text('Accept trip').last);
    await tester.pumpAndSettle();
    expect(find.text('Trip accepted'), findsOneWidget);
  });
}
