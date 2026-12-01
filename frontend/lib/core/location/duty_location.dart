import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../network/interceptors.dart';
import '../providers.dart';

/// A-1202 / D-37: while the driver is on duty and not on a trip, keep the server's "last known location" current
/// so suggestions match where the driver really is. The phone reports a new position after moving about 1 km;
/// it is sent with `PUT /driver/duty {onDuty: true, lat, lng}` at most every [minGap]. Android shows a foreground
/// notification while this runs. Trip tracking ([TripLocationService]) takes over during a trip.
class DutyLocationService {
  DutyLocationService(this._ref);

  final Ref _ref;
  StreamSubscription<Position>? _positions;
  DateTime? _lastSent;

  static const minGap = Duration(minutes: 2);
  static const distanceMetres = 1000;

  bool get running => _positions != null;

  Future<void> start({required String notificationTitle}) async {
    if (running || _ref.read(appConfigProvider).useMock || kIsWeb) return;
    try {
      final settings = defaultTargetPlatform == TargetPlatform.android
          ? AndroidSettings(
              distanceFilter: distanceMetres,
              intervalDuration: minGap,
              foregroundNotificationConfig: ForegroundNotificationConfig(
                notificationTitle: notificationTitle,
                notificationText: notificationTitle,
              ),
            )
          : const LocationSettings(distanceFilter: distanceMetres);
      _positions = Geolocator.getPositionStream(locationSettings: settings)
          .listen(
            (p) => unawaited(report(p.latitude, p.longitude, DateTime.now())),
            onError: (_) {},
          );
    } catch (_) {
      // Location unavailable — the driver stays on duty with the position sent when duty was switched on.
    }
  }

  Future<void> stop() async {
    await _positions?.cancel();
    _positions = null;
    _lastSent = null;
  }

  /// Cancels the stream without touching providers (safe inside provider disposal).
  void dispose() {
    _positions?.cancel();
    _positions = null;
  }

  /// Sends one position unless the last one went out less than [minGap] ago. Returns true when sent.
  /// Failures are ignored: the next movement tries again. (Public for tests.)
  Future<bool> report(double lat, double lng, DateTime now) async {
    final last = _lastSent;
    if (last != null && now.difference(last) < minGap) return false;
    _lastSent = now;
    try {
      await guardApi(
        () => _ref
            .read(dioProvider)
            .put<void>(
              '/driver/duty',
              data: {'onDuty': true, 'lat': lat, 'lng': lng},
            ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}

final dutyLocationProvider = Provider<DutyLocationService>((ref) {
  final s = DutyLocationService(ref);
  ref.onDispose(s.dispose);
  return s;
});
