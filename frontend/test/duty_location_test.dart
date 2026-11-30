import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tranix_app/core/location/duty_location.dart';

import 'helpers.dart';

void main() {
  test('A-1202 (D-37): on-duty position goes to PUT /driver/duty at most every 2 minutes', () async {
    final container = ProviderContainer(overrides: await mockAppOverrides());
    addTearDown(container.dispose);
    final duty = container.read(dutyLocationProvider);
    final t0 = DateTime(2026, 11, 30, 10);

    expect(await duty.report(12.90, 80.17, t0), isTrue);
    expect(await duty.report(12.91, 80.18, t0.add(const Duration(minutes: 1))), isFalse); // too soon
    expect(await duty.report(12.92, 80.19, t0.add(const Duration(minutes: 3))), isTrue);
  });

  test('A-1202: never starts in mock mode and stop is safe when not running', () async {
    final container = ProviderContainer(overrides: await mockAppOverrides());
    addTearDown(container.dispose);
    final duty = container.read(dutyLocationProvider);
    await duty.start(notificationTitle: 'On duty');
    expect(duty.running, isFalse);
    await duty.stop();
    expect(duty.running, isFalse);
  });
}
