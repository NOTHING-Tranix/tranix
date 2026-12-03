import 'dart:async';

import '../../core/refresh.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/errors/app_exception.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/location/duty_location.dart';
import '../../core/location/trip_location.dart';
import '../../core/network/interceptors.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/field_limits.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../../shared/labels.dart';
import '../../shared/models/models.dart';
import '../notifications/notifications_feature.dart';
import '../shared_shell/tab_screens.dart' show ProfileAvatarButton;
import 'package:flutter_map/flutter_map.dart' show CircleLayer, CircleMarker, MarkerLayer;

import '../../core/location/osm_map.dart';
import 'driver_feature.dart';

/// Contract §8 (trip execution).
class TripApi {
  TripApi(this._dio);

  final Dio _dio;

  Future<LoadDetail?> currentTrip() async {
    final res = await guardApi(() => _dio.get<dynamic>('/driver/current-trip'));
    return res.data is Map<String, dynamic> ? LoadDetail.fromJson(res.data as Map<String, dynamic>) : null;
  }

  Future<Map<String, dynamic>> reached(String id, OtpPurpose purpose, GeoPoint at, {String? reason}) async {
    final res = await guardApi(() => _dio.post<Map<String, dynamic>>('/driver/trips/$id/reached',
        data: {'purpose': wireName(purpose), 'lat': at.lat, 'lng': at.lng, 'reason': ?reason}));
    return res.data!;
  }

  Future<LoadDetail> verify(String id, OtpPurpose purpose, String code, GeoPoint at, {String? reason}) async {
    final res = await guardApi(() => _dio.post<Map<String, dynamic>>('/driver/trips/$id/otp/verify',
        data: {'purpose': wireName(purpose), 'code': code, 'lat': at.lat, 'lng': at.lng, 'reason': ?reason}));
    return LoadDetail.fromJson(res.data!);
  }

  Future<void> resend(String id, OtpPurpose purpose) =>
      guardApi(() => _dio.post<void>('/driver/trips/$id/otp/resend', data: {'purpose': wireName(purpose)}));

  Future<void> help(String id, OtpPurpose purpose, GeoPoint? at, String note) => guardApi(() => _dio.post<dynamic>(
      '/driver/trips/$id/otp/help', data: {'purpose': wireName(purpose), 'lat': ?at?.lat, 'lng': ?at?.lng, 'note': note}));

  Future<LoadDetail> requestAmount(String id, int amountInr, String reason) async => LoadDetail.fromJson((await guardApi(
          () => _dio.post<Map<String, dynamic>>('/driver/trips/$id/revisions', data: {'amountInr': amountInr, 'reason': reason})))
      .data!);

  Future<void> cancel(String id, String reason, String? note) =>
      guardApi(() => _dio.post<dynamic>('/driver/trips/$id/cancel', data: {'reason': reason, 'note': ?note}));

  Future<List<Map<String, dynamic>>> routeServices(String bbox, List<String> types) async {
    final res = await guardApi(() => _dio.get<List<dynamic>>('/map/route-services', queryParameters: {'bbox': bbox, 'types': types.join(',')}));
    return res.data!.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> restrictions(String bbox) async {
    final res = await guardApi(() => _dio.get<List<dynamic>>('/map/restrictions', queryParameters: {'bbox': bbox}));
    return res.data!.cast<Map<String, dynamic>>();
  }
}

final tripApiProvider = Provider<TripApi>((ref) => TripApi(ref.watch(dioProvider)));
final currentTripProvider = FutureProvider.autoDispose<LoadDetail?>((ref) => ref.watchApi(tripApiProvider).currentTrip());

const _locationUnavailable = 'LOCATION_UNAVAILABLE';

/// Current device position; the server checks distance. Only mock mode (emulator/tests) may fall back to the pin.
/// Otherwise a missing fix is an error: sending the pin as "here" would always pass the radius check (audit DR1).
@visibleForTesting
Future<GeoPoint> currentPositionOr(GeoPoint pin, {required bool mock, Future<GeoPoint> Function()? read}) async {
  try {
    if (read != null) return await read();
    final p = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 10));
    return GeoPoint(lat: p.latitude, lng: p.longitude);
  } catch (_) {
    if (mock) return pin;
    throw const AppException(kind: AppErrorKind.unknown, code: _locationUnavailable);
  }
}

String _tripError(AppLocalizations l, AppException e) =>
    e.code == _locationUnavailable ? l.locationNotSet : errorMessage(l, e);

/// Opens Google Maps turn-by-turn (architecture.md "Maps").
Future<void> openNavigation(Place to) async {
  final intent = Uri.parse('google.navigation:q=${to.lat},${to.lng}&mode=d');
  if (!await launchUrl(intent)) {
    await launchUrl(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${to.lat},${to.lng}'),
        mode: LaunchMode.externalApplication);
  }
}

/// DR-04 Current trip with one primary step button per status.
class CurrentTripScreen extends ConsumerStatefulWidget {
  const CurrentTripScreen({super.key});

  @override
  ConsumerState<CurrentTripScreen> createState() => _CurrentTripScreenState();
}

class _CurrentTripScreenState extends ConsumerState<CurrentTripScreen> {
  Timer? _poll;
  bool _busy = false;
  bool _trackingAsked = false;

  /// Delivery was just confirmed on this screen: offer the trip summary (History).
  bool _justDelivered = false;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) ref.invalidate(currentTripProvider);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(currentTripProvider);
    ref.invalidate(driverHomeProvider);
  }

  void _toast(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<GeoPoint> _here(GeoPoint pin) => currentPositionOr(pin, mock: ref.read(appConfigProvider).useMock);

  /// Starts background location from acceptance to delivery (after the explainer the first time).
  Future<void> _ensureTracking(LoadDetail t) async {
    final location = ref.read(tripLocationProvider);
    final l = AppLocalizations.of(context);
    // Ask once per screen visit: the 30 s poll rebuilds this screen and must not re-open the explainer or the
    // permission prompt after a "no" (audit DR2).
    if (location.running || ref.read(appConfigProvider).useMock || _trackingAsked) return;
    _trackingAsked = true;
    final prefs = ref.read(sharedPreferencesProvider);
    if (!(prefs.getBool('tranix.locationExplained') ?? false)) {
      final ok = await showConfirmSheet(context, title: l.locationExplainTitle, message: l.locationExplainBody, confirmLabel: l.allow);
      if (!ok) return;
      await prefs.setBool('tranix.locationExplained', true);
    }
    if (await TripLocationService.ensurePermission()) {
      await ref.read(dutyLocationProvider).stop(); // D-37: trip tracking takes over
      await location.start(t.id, notificationTitle: l.tripInProgress(t.code));
    }
  }

  Future<void> _step(LoadDetail t) async {
    final l = AppLocalizations.of(context);
    final api = ref.read(tripApiProvider);
    switch (t.status) {
      case LoadStatus.waitingForPickup || LoadStatus.amountNegotiation || LoadStatus.traveling:
        final pickup = t.status != LoadStatus.traveling;
        final purpose = pickup ? OtpPurpose.pickup : OtpPurpose.delivery;
        final pin = pickup ? t.pickup : t.drop;
        setState(() => _busy = true);
        try {
          final at = await _here(GeoPoint(lat: pin.lat, lng: pin.lng));
          var res = await api.reached(t.id, purpose, at);
          if (res['outsideRadius'] == true && res['otpSentTo'] == null && mounted) {
            final reason = await _askText(l.outsideRadiusTitle(res['distanceM'] as int), l.outsideRadiusBody);
            if (reason == null) return;
            res = await api.reached(t.id, purpose, at, reason: reason);
          }
          _refresh();
          if (mounted) setState(() => _busy = false);
          if (mounted) await _otpSheet(t, purpose, res['otpSentTo'] as String?);
        } on AppException catch (e) {
          _toast(_tripError(l, e));
        } finally {
          if (mounted && _busy) setState(() => _busy = false);
        }
      case LoadStatus.locationReached:
        await _otpSheet(t, OtpPurpose.pickup, null);
      case LoadStatus.arrivedDestination:
        await _otpSheet(t, OtpPurpose.delivery, null);
      default:
        break;
    }
  }

  Future<String?> _askText(String title, String body, {String? label}) async {
    final c = TextEditingController();
    final l = AppLocalizations.of(context);
    final text = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(body),
          TextField(
            key: const Key('ask-text'),
            controller: c,
            inputFormatters: Inputs.text(FieldLimits.note),
            decoration: InputDecoration(labelText: label ?? l.reasonLabel),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(l.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(d, c.text.trim().isEmpty ? null : c.text.trim()), child: Text(l.sendAction)),
        ],
      ),
    );
    c.dispose();
    return text;
  }

  /// DR-05 OTP sheet: 6 boxes, resend, "Can't get OTP?".
  Future<void> _otpSheet(LoadDetail t, OtpPurpose purpose, String? sentTo) async {
    final l = AppLocalizations.of(context);
    final api = ref.read(tripApiProvider);
    final pin = purpose == OtpPurpose.pickup ? t.pickup : t.drop;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => _OtpSheet(
        title: purpose == OtpPurpose.pickup ? l.otpAskSender : l.otpAskReceiver,
        sentTo: sentTo,
        onVerify: (code) async {
          final at = await _here(GeoPoint(lat: pin.lat, lng: pin.lng));
          try {
            await api.verify(t.id, purpose, code, at);
          } on AppException catch (e) {
            if (e.fieldError('reason') != null && c.mounted) {
              final reason = await _askText(l.outsideRadiusBody, e.fieldError('reason')!);
              if (reason == null) rethrow;
              await api.verify(t.id, purpose, code, at, reason: reason);
            } else {
              rethrow;
            }
          }
          if (purpose == OtpPurpose.delivery) {
            await ref.read(tripLocationProvider).stop();
            if (mounted) setState(() => _justDelivered = true);
          }
          _refresh();
        },
        onResend: () => api.resend(t.id, purpose),
        onHelp: () async {
          final note = await _askText(l.cantGetOtp, '', label: l.helpNote);
          if (note == null) return;
          GeoPoint? at;
          try {
            at = await _here(GeoPoint(lat: pin.lat, lng: pin.lng));
          } on AppException {
            at = null; // help works without a position; never send the pin as "here"
          }
          await api.help(t.id, purpose, at, note);
          _toast(l.helpSent);
        },
      ),
    );
  }

  Future<void> _requestAmount(LoadDetail t) async {
    final l = AppLocalizations.of(context);
    final amount = TextEditingController();
    final reason = TextEditingController();
    // Send is enabled only for an amount above 0 and a reason, so nothing is dropped silently (audit DR4).
    bool valid() => (int.tryParse(amount.text) ?? 0) > 0 && reason.text.trim().isNotEmpty;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setState) => AlertDialog(
          title: Text(l.requestAmount),
          scrollable: true,
          content: Column(spacing: Gap.lg, mainAxisSize: MainAxisSize.min, children: [
            TextField(
              key: const Key('rev-amount'),
              controller: amount,
              keyboardType: TextInputType.number,
              inputFormatters: Inputs.amount(),
              decoration: InputDecoration(labelText: l.newAmount),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              key: const Key('rev-reason'),
              controller: reason,
              inputFormatters: Inputs.text(FieldLimits.note),
              decoration: InputDecoration(labelText: l.reasonLabel),
              onChanged: (_) => setState(() {}),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.actionCancel)),
            FilledButton(onPressed: valid() ? () => Navigator.pop(d, true) : null, child: Text(l.sendAction)),
          ],
        ),
      ),
    );
    final a = int.tryParse(amount.text);
    final r = reason.text.trim();
    amount.dispose();
    reason.dispose();
    if (ok != true || a == null || r.isEmpty) return;
    try {
      await ref.read(tripApiProvider).requestAmount(t.id, a, r);
      _refresh();
    } on AppException catch (e) {
      _toast(errorMessage(l, e));
    }
  }

  Future<void> _cancel(LoadDetail t) async {
    final l = AppLocalizations.of(context);
    const reasons = ['TRUCK_BREAKDOWN', 'EMERGENCY', 'SHIPPER_CHANGED_DETAILS', 'AMOUNT_NOT_AGREED', 'TOO_FAR', 'OTHER'];
    final reason = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.cancelTrip, style: Theme.of(c).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(l.cancelOutcomeKept('-5')),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final r in reasons) ActionChip(label: Text(cancelReasonLabel(l, r)), onPressed: () => Navigator.pop(c, r)),
            ]),
          ]),
        ),
      ),
    );
    if (reason == null) return;
    String? note;
    if (reason == 'OTHER') {
      note = await _askText(l.cancelTrip, '', label: l.noteLabel);
      if (note == null) return;
    }
    // Second step before an irreversible cancel with a trust-score penalty (audit DR3).
    if (!mounted) return;
    final sure = await showConfirmSheet(context,
        title: l.areYouSure, message: '${cancelReasonLabel(l, reason)}\n${l.cancelOutcomeKept('-5')}', confirmLabel: l.cancelTrip);
    if (!sure) return;
    try {
      await ref.read(tripApiProvider).cancel(t.id, reason, note);
      await ref.read(tripLocationProvider).stop();
      _refresh();
    } on AppException catch (e) {
      _toast(errorMessage(l, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final trip = ref.watch(currentTripProvider);
    final limit = ref.watch(publicSettingsProvider).value?.revisionLimit ?? 5;
    return Scaffold(
      appBar: AppBar(title: Text(l.navCurrentTrip), actions: const [NotificationBell(), ProfileAvatarButton()]),
      body: AppRefreshIndicator(
        onRefresh: () async => _refresh(),
        child: AsyncView(
          value: trip,
          onRetry: _refresh,
          data: (t) {
            if (t == null) {
              return ListView(children: [
                EmptyState(
                  icon: _justDelivered ? Icons.check_circle_outline : Icons.route_outlined,
                  message: _justDelivered ? l.tripDone : l.noActiveTrip,
                  action: _justDelivered
                      ? FilledButton(onPressed: () => context.go('${Routes.driver}/history'), child: Text(l.viewTripSummary))
                      : OutlinedButton(onPressed: () => context.go('${Routes.driver}/suggestions'), child: Text(l.viewSuggestions)),
                ),
              ]);
            }
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _ensureTracking(t);
            });
            final beforePickup = t.status == LoadStatus.accepted ||
                t.status == LoadStatus.waitingForPickup ||
                t.status == LoadStatus.amountNegotiation;
            final pending = t.revisions.any((r) => r.status == RevisionStatus.pending);
            // The server only moves a trip through "reached" and the two OTP steps.
            final stepLabel = switch (t.status) {
              LoadStatus.waitingForPickup || LoadStatus.amountNegotiation => l.stepReachedPickup,
              LoadStatus.locationReached => l.confirmLoading,
              LoadStatus.traveling => l.stepReachedDrop,
              LoadStatus.arrivedDestination => l.confirmDeliveryDone,
              _ => null,
            };
            final toDrop = t.status == LoadStatus.pickedUp ||
                t.status == LoadStatus.traveling ||
                t.status == LoadStatus.arrivedDestination;
            final next = toDrop ? t.drop : t.pickup;
            return ListView(
              padding: pagePadding(context),
              children: [
                AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CardHeader(t.code, badge: StatusChip.load(context, t.status)),
                    const SizedBox(height: Gap.sm),
                    Text(l.agreedPayment, style: Theme.of(context).textTheme.bodySmall),
                    MoneyText(t.agreedAmountInr, large: true),
                    if (t.deliveryEta != null) ...[
                      const SizedBox(height: Gap.sm),
                      Text(l.deliveryEstimate, style: Theme.of(context).textTheme.bodySmall),
                      Text(Fmt.dateTime(t.deliveryEta!), style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ]),
                ),
                // One primary action, near the top where a driver sees it at once.
                if (stepLabel != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Gap.xs),
                    child: SizedBox(
                      height: 64,
                      child: PrimaryButton(key: const Key('step'), label: stepLabel, loading: _busy, onPressed: () => _step(t)),
                    ),
                  ),
                if (t.status != LoadStatus.delivered)
                  SizedBox(
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: () => openNavigation(next),
                      icon: const Icon(Icons.navigation),
                      label: Text(l.startNavigation),
                    ),
                  ),
                SectionTitle(l.tripProgress),
                _TripProgress(status: t.status),
                SectionTitle(l.goodsLabel),
                AppCard(
                  child: Column(children: [
                    _Field(l.goodsLabel, '${t.goodsType}${t.description == null ? '' : ' · ${t.description}'}'),
                    _Field(l.quantityLabel, '${t.quantity} ${unitLabel(l, t.quantityUnit)}'),
                    _Field(l.weightLabel, Fmt.tonnes(t.weightTonnes)),
                  ]),
                ),
                _PlaceCard(icon: Icons.trip_origin, title: l.pickupAt, place: t.pickup, person: t.senderName,
                    mobile: t.senderMobile, callLabel: l.callSender, when: Fmt.dateTime(t.pickupWindowStart)),
                _PlaceCard(icon: Icons.location_on, title: l.dropAt, place: t.drop, person: t.receiverName,
                    mobile: t.receiverMobile, callLabel: l.callReceiver),
                SectionTitle(l.roadHelp),
                MapLayers(center: GeoPoint(lat: next.lat, lng: next.lng)),
                const SizedBox(height: Gap.lg),
                if (beforePickup) ...[
                  OutlinedButton(
                    key: const Key('request-amount'),
                    onPressed: pending || t.revisionsUsed >= limit ? null : () => _requestAmount(t),
                    child: Text(pending ? l.amountPendingWait : '${l.requestAmount} (${l.amountUsed(t.revisionsUsed, limit)})'),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                    onPressed: () => _cancel(t),
                    child: Text(l.cancelTrip),
                  ),
                ],
                if (!beforePickup && t.status != LoadStatus.delivered)
                  TextButton(onPressed: () => context.push(Routes.support), child: Text(l.support)),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The six stages of a trip; the current one is highlighted.
class _TripProgress extends StatelessWidget {
  const _TripProgress({required this.status});

  final LoadStatus status;

  static int stageOf(LoadStatus s) => switch (s) {
        LoadStatus.locationReached => 1,
        LoadStatus.pickedUp => 2,
        LoadStatus.traveling => 3,
        LoadStatus.arrivedDestination => 4,
        LoadStatus.delivered => 5,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stages = [l.stageAccepted, l.stageAtPickup, l.stageLoaded, l.stageTransit, l.stageAtDrop, l.stageDone];
    final current = stageOf(status);
    return AppCard(
      child: Column(children: [
        for (var i = 0; i < stages.length; i++)
          Semantics(
            selected: i == current,
            child: Container(
              key: Key('stage-$i${i == current ? '-current' : ''}'),
              decoration: BoxDecoration(
                color: i == current ? theme.colorScheme.primaryContainer : null,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: Gap.sm, vertical: 6),
              child: Row(children: [
                Icon(
                  i < current ? Icons.check_circle : (i == current ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                  size: 20,
                  color: i <= current ? theme.colorScheme.primary : theme.colorScheme.outline,
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Text('${i + 1}. ${stages[i]}', style: TextStyle(fontWeight: i == current ? FontWeight.w700 : null)),
                ),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: Gap.xs),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 2, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(flex: 3, child: Text(value)),
        ]),
      );
}

/// Full address, contact name and a labelled call button.
class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.icon, required this.title, required this.place, required this.person,
      required this.mobile, required this.callLabel, this.when});

  final IconData icon;
  final String title;
  final Place place;
  final String person;
  final String mobile;
  final String callLabel;
  final String? when;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Theme.of(context).textTheme.bodySmall),
        InfoRow(icon, place.address),
        if (place.landmark != null) InfoRow(Icons.flag_outlined, place.landmark!),
        InfoRow(Icons.person_outline, person),
        if (when != null) InfoRow(Icons.schedule, when!),
        const SizedBox(height: Gap.sm),
        Tooltip(
          message: callLabel,
          child: OutlinedButton.icon(
            onPressed: () => launchUrl(Uri(scheme: 'tel', path: mobile)),
            icon: const Icon(Icons.call),
            label: Text(callLabel),
          ),
        ),
      ]),
    );
  }
}

class _OtpSheet extends StatefulWidget {
  const _OtpSheet({required this.title, required this.sentTo, required this.onVerify, required this.onResend, required this.onHelp});

  final String title;
  final String? sentTo;
  final Future<void> Function(String code) onVerify;
  final Future<void> Function() onResend;
  final Future<void> Function() onHelp;

  @override
  State<_OtpSheet> createState() => _OtpSheetState();
}

class _OtpSheetState extends State<_OtpSheet> {
  String? _error;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, {bool close = false}) async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (close && mounted) Navigator.pop(context);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = _tripError(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          if (widget.sentTo != null) Text(l.otpSentToMobile(widget.sentTo!)),
          const SizedBox(height: 16),
          OtpInput(key: const Key('trip-otp'), errorText: _error, onCompleted: (code) => _run(() => widget.onVerify(code), close: true)),
          if (_busy) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Row(children: [
            TextButton(onPressed: _busy ? null : () => _run(widget.onResend), child: Text(l.resendOtp)),
            const Spacer(),
            TextButton(onPressed: _busy ? null : () => _run(widget.onHelp), child: Text(l.cantGetOtp)),
          ]),
        ]),
      ),
    );
  }
}

/// A-507 map layers as chips + nearby list (works without a Maps key; markers come with the key, F-5).
class MapLayers extends ConsumerStatefulWidget {
  const MapLayers({super.key, required this.center});

  final GeoPoint center;

  @override
  ConsumerState<MapLayers> createState() => _MapLayersState();
}

class _MapLayersState extends ConsumerState<MapLayers> {
  String? _layer;
  List<Map<String, dynamic>> _items = const [];

  Future<void> _load(String layer) async {
    final c = widget.center;
    final bbox = '${c.lng - 0.5},${c.lat - 0.5},${c.lng + 0.5},${c.lat + 0.5}';
    final api = ref.read(tripApiProvider);
    try {
      final items = layer == 'RESTRICTIONS' ? await api.restrictions(bbox) : await api.routeServices(bbox, [layer]);
      if (mounted) setState(() => _items = items);
    } catch (_) {
      if (mounted) setState(() => _items = const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final layers = {
      'PETROL': l.layerPetrol,
      'WEIGHBRIDGE': l.layerWeighbridge,
      'PUNCTURE': l.layerPuncture,
      'TOLL': l.layerToll,
      'RESTRICTIONS': l.layerRestrictions,
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final e in layers.entries)
          FilterChip(
            label: Text(e.value),
            selected: _layer == e.key,
            onSelected: (on) {
              setState(() {
                _layer = on ? e.key : null;
                _items = const [];
              });
              if (on) _load(e.key);
            },
          ),
      ]),
      if (_items.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 220,
              child: OsmMap(center: widget.center, zoom: 10, children: [
                if (_layer == 'RESTRICTIONS')
                  CircleLayer(circles: [
                    for (final item in _items)
                      CircleMarker(
                        point: ll(GeoPoint(lat: (item['lat'] as num).toDouble(), lng: (item['lng'] as num).toDouble())),
                        radius: ((item['radiusKm'] as num?) ?? 1).toDouble() * 1000,
                        useRadiusInMeter: true,
                        color: Colors.red.withValues(alpha: 0.2),
                        borderColor: Colors.red,
                        borderStrokeWidth: 2,
                      ),
                  ]),
                MarkerLayer(markers: [
                  pin(widget.center, icon: Icons.flag, color: Theme.of(context).colorScheme.primary, size: 30),
                  for (final item in _items)
                    pin(GeoPoint(lat: (item['lat'] as num).toDouble(), lng: (item['lng'] as num).toDouble()),
                        icon: _layer == 'RESTRICTIONS' ? Icons.block : Icons.place, color: Colors.orange, size: 28, tooltip: '${item['name']}'),
                ]),
              ]),
            ),
          ),
        ),
      for (final item in _items)
        ListTile(
          dense: true,
          leading: Icon(_layer == 'RESTRICTIONS' ? Icons.block : Icons.place_outlined),
          title: Text('${item['name']}'),
          subtitle: _layer == 'RESTRICTIONS' && item['noEntryFrom'] != null
              ? Text(l.noEntryHours('${item['noEntryFrom']}', '${item['noEntryTo']}'))
              : null,
          onTap: () => openNavigation(Place(lat: (item['lat'] as num).toDouble(), lng: (item['lng'] as num).toDouble(), address: '${item['name']}')),
        ),
    ]);
  }
}
