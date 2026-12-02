import 'package:material_ui/material_ui.dart' show Scrollable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tranix_app/app.dart';

import 'helpers.dart';

void main() {
  Future<void> openAsLoadProvider(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(overrides: await mockAppOverrides(), child: const TranixApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open as Load Provider'));
    await tester.pumpAndSettle();
  }

  testWidgets('A-304: home shows notification cards; bell opens tabs', (tester) async {
    await openAsLoadProvider(tester);
    await tester.scrollUntilVisible(find.textContaining('Recent Activity'), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.textContaining('Recent Activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Recent Activity'));
    await tester.pumpAndSettle();
    expect(find.textContaining('TRX-000123 picked up'), findsOneWidget);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Trips'), findsWidgets);
    expect(find.byTooltip('Mark all read'), findsOneWidget);
    expect(find.text('TRX-000123 picked up'), findsOneWidget);
  });

  testWidgets('A-301: wallet shows balance, charges, chips and transactions', (tester) async {
    await openAsLoadProvider(tester);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('My wallet'), 200, scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.text('My wallet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My wallet'));
    await tester.pumpAndSettle();
    expect(find.text('₹1,250'), findsOneWidget);
    expect(find.text('Posting charge ₹50 · Trip charge ₹50'), findsOneWidget);
    expect(find.text('₹500'), findsOneWidget);
    expect(find.text('₹2,000'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('TXN-000045'), 200);
    expect(find.textContaining('TXN-000045'), findsOneWidget);
  });
}
