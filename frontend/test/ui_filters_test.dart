import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tranix_app/app.dart';

import 'helpers.dart';

void main() {
  Future<void> open(WidgetTester tester, String role) async {
    await tester.pumpWidget(ProviderScope(overrides: await mockAppOverrides(), child: const TranixApp()));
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

  testWidgets('driver search and status filter work together', (tester) async {
    await open(tester, 'Organization');
    await tap(tester, find.text('Drivers').last);
    await tap(tester, find.text('Not allocated (1)'));
    expect(find.text('Kumar V'), findsOneWidget);
    expect(find.text('Selvam R'), findsNothing);
    await tester.enterText(find.byType(TextField), 'selvam');
    await tester.pumpAndSettle();
    expect(find.text('Kumar V'), findsNothing);
    expect(find.text('Nothing matches your search or filters'), findsOneWidget);
  });

  testWidgets('trip card shows driver and truck and opens details', (tester) async {
    await open(tester, 'Organization');
    await tap(tester, find.text('Trips').last);
    await tester.scrollUntilVisible(find.text('TRX-000123'), 100, scrollable: find.byType(Scrollable).first);
    expect(find.text('Selvam R'), findsOneWidget);
    expect(find.text('TN38CD5678'), findsOneWidget);
    await tap(tester, find.text('TRX-000123'));
    expect(find.text('Trip details'), findsOneWidget);
  });

  testWidgets('incoming loads filter by stage', (tester) async {
    await open(tester, 'Receiver');
    await tap(tester, find.text('In transit (1)'));
    expect(find.text('TRX-000123'), findsOneWidget);
    expect(find.text('TRX-000125'), findsNothing);
  });

  testWidgets('shortage or damage asks for the issue details', (tester) async {
    await open(tester, 'Receiver');
    await tap(tester, find.text('TRX-000123'));
    await tester.scrollUntilVisible(find.text('Shortage or damage'), 150, scrollable: find.byType(Scrollable).last);
    expect(find.byKey(const Key('qty-received')), findsNothing);
    await tap(tester, find.text('Shortage or damage'));
    await tester.scrollUntilVisible(find.byKey(const Key('qty-received')), 150, scrollable: find.byType(Scrollable).last);
    expect(find.text('Damaged goods'), findsOneWidget);
  });
}
