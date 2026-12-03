import 'package:dio/dio.dart';
import '../shared_shell/welcome_banner.dart';
import '../../core/refresh.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/errors/app_exception.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/interceptors.dart';
import '../../core/providers.dart';
import '../../core/router/deep_link.dart';
import '../../core/router/routes.dart';
import '../../core/session/session_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/field_limits.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../shared/labels.dart';
import '../../shared/models/models.dart';
import '../driver/driver_feature.dart' show truckStatusChip;
import '../profile/presentation/labels.dart' show DocumentCard, docTypeLabel, documentChip, documentState, expiresWithin, verificationChip, verificationLabel;
import '../notifications/notifications_feature.dart';
import '../profile/application/profile_providers.dart';
import '../shared_shell/tab_screens.dart';

/// `GET /org/trips` row: LoadSummary plus the assigned driver and truck ids.
class OrgTrip {
  OrgTrip(this.load, this.driverId, this.truckId);

  factory OrgTrip.fromJson(Map<String, dynamic> j) =>
      OrgTrip(LoadSummary.fromJson(j), j['driverId'] as String?, j['truckId'] as String?);

  final LoadSummary load;
  final String? driverId;
  final String? truckId;
}

/// Contract §9 — Organization.
class OrgApi {
  OrgApi(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> dashboard() async => (await guardApi(() => _dio.get<Map<String, dynamic>>('/org/dashboard'))).data!;

  Future<List<Truck>> trucks() async =>
      [for (final e in (await guardApi(() => _dio.get<List<dynamic>>('/org/trucks'))).data!) Truck.fromJson(e as Map<String, dynamic>)];

  Future<Truck> saveTruck(String? id, String number, VehicleType type, num capacity) async {
    final body = {'number': number, 'vehicleType': wireName(type), 'capacityTonnes': capacity};
    return Truck.fromJson((await guardApi(() => id == null
            ? _dio.post<Map<String, dynamic>>('/org/trucks', data: body)
            : _dio.put<Map<String, dynamic>>('/org/trucks/$id', data: body)))
        .data!);
  }

  Future<void> deactivateTruck(String id) => guardApi(() => _dio.post<void>('/org/trucks/$id/deactivate'));

  Future<Map<String, dynamic>> truckLocation(String id) async =>
      (await guardApi(() => _dio.get<Map<String, dynamic>>('/org/trucks/$id/location'))).data!;

  Future<List<Map<String, dynamic>>> drivers() async =>
      [for (final e in (await guardApi(() => _dio.get<List<dynamic>>('/org/drivers'))).data!) e as Map<String, dynamic>];

  Future<void> invite(String name, String mobile) => guardApi(() => _dio.post<void>('/org/drivers', data: {'name': name, 'mobile': mobile}));

  Future<Map<String, dynamic>> performance(String driverId) async =>
      (await guardApi(() => _dio.get<Map<String, dynamic>>('/org/drivers/$driverId/performance'))).data!;

  Future<List<Map<String, dynamic>>> allocations() async =>
      [for (final e in (await guardApi(() => _dio.get<List<dynamic>>('/org/allocations'))).data!) e as Map<String, dynamic>];

  Future<void> allocate(String driverId, String truckId) =>
      guardApi(() => _dio.post<void>('/org/allocations', data: {'driverId': driverId, 'truckId': truckId}));

  Future<void> setAllocationStatus(String id, String status) => guardApi(() => _dio.put<void>('/org/allocations/$id', data: {'status': status}));

  Future<void> removeAllocation(String id) => guardApi(() => _dio.delete<void>('/org/allocations/$id'));

  Map<String, dynamic> _tripQuery(String? by, String? id) => {'by': ?by, 'id': ?id};

  Future<List<OrgTrip>> trips({String? by, String? id}) async => [
        for (final e in (await guardApi(() => _dio.get<List<dynamic>>('/org/trips', queryParameters: _tripQuery(by, id)))).data!)
          OrgTrip.fromJson(e as Map<String, dynamic>),
      ];

  Future<Uint8List> exportCsv({String? by, String? id}) async => Uint8List.fromList((await guardApi(() => _dio.get<List<int>>(
          '/org/trips/export',
          queryParameters: _tripQuery(by, id),
          options: Options(responseType: ResponseType.bytes))))
      .data!);
}

final orgApiProvider = Provider<OrgApi>((ref) => OrgApi(ref.watch(dioProvider)));
final orgDashboardProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) => ref.watchApi(orgApiProvider).dashboard());
final orgTrucksProvider = FutureProvider.autoDispose<List<Truck>>((ref) => ref.watchApi(orgApiProvider).trucks());
final orgDriversProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) => ref.watchApi(orgApiProvider).drivers());
final orgAllocationsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) => ref.watchApi(orgApiProvider).allocations());
final orgTripsProvider = FutureProvider.autoDispose.family<List<OrgTrip>, (String?, String?)>(
    (ref, k) => ref.watchApi(orgApiProvider).trips(by: k.$1, id: k.$2));

void _refreshFleet(WidgetRef ref) {
  ref.invalidate(orgTrucksProvider);
  ref.invalidate(orgDriversProvider);
  ref.invalidate(orgAllocationsProvider);
  ref.invalidate(orgDashboardProvider);
}

Future<bool> _run(BuildContext context, Future<void> Function() action) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
    return false;
  }
}

AppBar _bar(String title) => AppBar(title: Text(title), actions: const [NotificationBell(), ProfileAvatarButton()]);

// ---------------------------------------------------------------- OR-01 dashboard (A-801)

class OrgDashboardScreen extends ConsumerWidget {
  const OrgDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: _bar(l.navDashboard),
      body: AsyncView(
        value: ref.watch(orgDashboardProvider),
        onRetry: () => ref.invalidate(orgDashboardProvider),
        data: (d) {
          final trucks = (d['trucks'] as Map?) ?? const {};
          final drivers = (d['drivers'] as Map?) ?? const {};
          int n(Object? v) => (v as num?)?.toInt() ?? 0;
          void toTrucks() => context.go('${Routes.org}/trucks');
          void toDrivers() => context.go('${Routes.org}/drivers');
          void toTrips() => context.go('${Routes.org}/trips');
          Widget stat(String label, Object? value, IconData icon, VoidCallback? onTap) =>
              StatTile(label: label, value: n(value), icon: icon, onTap: onTap);
          final session = ref.watch(sessionProvider);
          final me = session is SignedIn ? session.me : null;
          final orgName = ref.watch(roleProfileProvider).value?['orgName'] as String? ?? me?.name ?? '';
          final allocations = ref.watch(orgAllocationsProvider).value ?? const [];
          final driverList = ref.watch(orgDriversProvider).value ?? const <Map<String, dynamic>>[];
          final available = driverList
              .where((x) => _driverState(x, _allocationOf(allocations, x['id'])) == _DriverFilter.available)
              .length;
          final unverified = driverList.where(_pendingVerification).length;
          final activity = [
            ...?ref.watch(notificationsProvider(NotificationTab.trips)).value?.items,
            ...?ref.watch(notificationsProvider(NotificationTab.account)).value?.items,
          ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          final alerts = [
            (l.truckDocumentsPending, n(trucks['documentsPending']), Icons.description_outlined, toTrucks),
            (l.docsExpiringSoon, n(trucks['documentsExpiring']), Icons.event_busy_outlined, toTrucks),
            (l.alertUnallocated, n(drivers['unallocated']), Icons.person_off_outlined, toDrivers),
            (l.alertVerification, unverified, Icons.pending_actions_outlined, toDrivers),
          ].where((a) => a.$2 > 0).toList();
          return AppRefreshIndicator(
            onRefresh: () async {
              ref.invalidate(orgDashboardProvider);
              ref.invalidate(orgDriversProvider);
              ref.invalidate(orgAllocationsProvider);
              ref.invalidate(notificationsProvider(NotificationTab.trips));
              ref.invalidate(notificationsProvider(NotificationTab.account));
            },
            child: ListView(padding: pagePadding(context), children: [
              const ModuleWelcomeBanner(),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.orgOverview, style: Theme.of(context).textTheme.bodySmall),
                  CardHeader(orgName, badge: me == null ? null : verificationChip(context, me.verificationStatus)),
                  InfoRow(Icons.local_shipping_outlined, '${l.totalTrucks}: ${n(trucks['total'])}'),
                  InfoRow(Icons.badge_outlined, '${l.totalDrivers}: ${n(drivers['total'])}'),
                ]),
              ),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.walletBalance, style: Theme.of(context).textTheme.bodySmall),
                  MoneyText(n(d['walletBalanceInr']), large: true),
                  Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [
                    FilledButton.icon(onPressed: () => context.push(Routes.wallet), icon: const Icon(Icons.add), label: Text(l.topUp)),
                    OutlinedButton.icon(
                      onPressed: () => context.push(Routes.wallet),
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: Text(l.transactionHistory),
                    ),
                  ]),
                ]),
              ),
              SectionTitle(l.operationsTitle),
              StatGrid(children: [
                stat(l.activeTrips, d['activeTrips'], Icons.route_outlined, toTrips),
                stat(l.availableTrucks, trucks['idle'], Icons.local_shipping_outlined, toTrucks),
                stat(l.availableDrivers, available, Icons.person_outline, toDrivers),
                stat(l.pendingCount, alerts.fold<int>(0, (sum, a) => sum + a.$2), Icons.pending_actions_outlined, null),
                stat(l.shippersPreferYou, d['preferredByShippersCount'], Icons.favorite_border, null),
              ]),
              SectionTitle(l.pendingActions),
              if (alerts.isEmpty) AppCard(child: InfoRow(Icons.check_circle_outline, l.noPendingActions)),
              for (final (label, count, icon, open) in alerts)
                Card(
                  color: context.statusColors.warningBg,
                  child: ListTile(
                    leading: Icon(icon, color: context.statusColors.warning),
                    title: Text(label),
                    trailing: Text('$count', style: Theme.of(context).textTheme.titleLarge),
                    onTap: open,
                  ),
                ),
              SectionTitle(l.navTrucks),
              StatGrid(children: [
                stat(l.totalLabel, trucks['total'], Icons.local_shipping_outlined, toTrucks),
                stat(l.truckOnTrip, trucks['onTrip'], Icons.route_outlined, toTrucks),
                stat(l.idleLabel, trucks['idle'], Icons.pause_circle_outline, toTrucks),
                stat(l.truckDocumentsPending, trucks['documentsPending'], Icons.description_outlined, toTrucks),
              ]),
              SectionTitle(l.navDrivers),
              StatGrid(children: [
                stat(l.totalLabel, drivers['total'], Icons.badge_outlined, toDrivers),
                stat(l.onDuty, drivers['onDuty'], Icons.check_circle_outline, toDrivers),
                stat(l.truckOnTrip, drivers['onTrip'], Icons.route_outlined, toDrivers),
                stat(l.notAllocated, drivers['unallocated'], Icons.link_off, toDrivers),
              ]),
              SectionTitle(l.tabRecentActivity),
              if (activity.isEmpty) EmptyState(icon: Icons.history, message: l.emptyActivity),
              for (final note in activity.take(5))
                AppCard(
                  onTap: note.route == null ? null : () => openDeepLink(GoRouter.of(context), note.route!),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(note.title, style: Theme.of(context).textTheme.titleMedium),
                    Text(note.body),
                    InfoRow(Icons.schedule, Fmt.dateTime(note.createdAt)),
                  ]),
                ),
            ]),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- OR-02 trucks (A-802)

Widget _truckDocsChip(BuildContext context, Truck t) {
  final l = AppLocalizations.of(context);
  final c = context.statusColors;
  final docs = t.documents;
  if (docs.isEmpty) return StatusChip(label: l.noDocuments, color: c.neutral);
  if (docs.any((d) => d.status == DocumentStatus.rejected)) return documentChip(context, DocumentStatus.rejected);
  if (docs.any((d) => expiresWithin(d, 0))) return StatusChip(label: l.docsExpired, color: c.error);
  if (docs.any((d) => expiresWithin(d, 30))) return StatusChip(label: l.docsExpiring, color: c.warning);
  if (docs.every((d) => d.status == DocumentStatus.approved)) return StatusChip(label: l.docsVerified, color: c.success);
  return documentChip(context, DocumentStatus.pending);
}

const _truckDocTypes = [DocumentType.rc, DocumentType.insurance, DocumentType.nationalPermit];

String _docSummary(BuildContext context, Truck t, DocumentType type) {
  final d = t.documents.where((x) => x.type == type).firstOrNull;
  return d == null ? AppLocalizations.of(context).noDocuments : documentState(context, d).label;
}

enum _TruckFilter { all, available, allocated, onTrip, documentsPending, expiring, inactive }

class OrgTrucksScreen extends ConsumerStatefulWidget {
  const OrgTrucksScreen({super.key});

  @override
  ConsumerState<OrgTrucksScreen> createState() => _OrgTrucksScreenState();
}

class _OrgTrucksScreenState extends ConsumerState<OrgTrucksScreen> {
  _TruckFilter _filter = _TruckFilter.all;
  String _query = '';

  bool _matches(Truck t, _TruckFilter f) => switch (f) {
        _TruckFilter.all => true,
        _TruckFilter.available => t.status == TruckStatus.available,
        _TruckFilter.allocated => t.status == TruckStatus.allocated,
        _TruckFilter.onTrip => t.status == TruckStatus.onTrip,
        _TruckFilter.documentsPending => t.status == TruckStatus.documentsPending,
        _TruckFilter.expiring => t.documents.any((d) => expiresWithin(d, 30)),
        _TruckFilter.inactive => t.status == TruckStatus.inactive,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = {
      _TruckFilter.all: l.allItems,
      _TruckFilter.available: l.truckAvailable,
      _TruckFilter.allocated: l.truckAllocated,
      _TruckFilter.onTrip: l.truckOnTrip,
      _TruckFilter.documentsPending: l.truckDocumentsPending,
      _TruckFilter.expiring: l.docsExpiring,
      _TruckFilter.inactive: l.truckInactive,
    };
    return Scaffold(
      appBar: _bar(l.navTrucks),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTruckForm(context, ref, null),
        icon: const Icon(Icons.add),
        label: Text(l.addOrgTruck),
      ),
      body: AsyncView(
        value: ref.watch(orgTrucksProvider),
        onRetry: () => ref.invalidate(orgTrucksProvider),
        data: (list) {
          if (list.isEmpty) return EmptyState(icon: Icons.local_shipping_outlined, message: l.noTrucksYet);
          final shown = list
              .where((t) =>
                  _matches(t, _filter) && '${t.number} ${t.allocatedDriver?['name'] ?? ''}'.toLowerCase().contains(_query))
              .toList();
          return AppRefreshIndicator(
            onRefresh: () async => ref.invalidate(orgTrucksProvider),
            child: ListView(padding: pagePadding(context, bottom: 88), children: [
              Text(l.registerTruckHint, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: Gap.md),
              SearchField(hint: l.searchTrucks, onChanged: (v) => setState(() => _query = v)),
              FilterTabs<_TruckFilter>(
                options: [for (final f in _TruckFilter.values) (f, labels[f]!, list.where((t) => _matches(t, f)).length)],
                selected: _filter,
                onSelected: (f) => setState(() => _filter = f),
              ),
              if (shown.isEmpty) EmptyState(icon: Icons.search_off, message: l.noMatches),
              for (final t in shown)
                AppCard(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OrgTruckScreen(truckId: t.id))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CardHeader(t.number, badge: truckStatusChip(context, t.status)),
                    InfoRow(Icons.local_shipping_outlined, '${vehicleLabel(l, t.vehicleType)} · ${Fmt.tonnes(t.capacityTonnes)}'),
                    InfoRow(Icons.person_outline, (t.allocatedDriver?['name'] as String?) ?? l.notAllocated),
                    for (final type in _truckDocTypes)
                      InfoRow(Icons.description_outlined, '${docTypeLabel(l, type)}: ${_docSummary(context, t, type)}'),
                    const SizedBox(height: Gap.sm),
                    _truckDocsChip(context, t),
                  ]),
                ),
            ]),
          );
        },
      ),
    );
  }
}

Future<void> showTruckForm(BuildContext context, WidgetRef ref, Truck? truck) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _TruckForm(truck: truck),
    );

class _TruckForm extends ConsumerStatefulWidget {
  const _TruckForm({this.truck});

  final Truck? truck;

  @override
  ConsumerState<_TruckForm> createState() => _TruckFormState();
}

class _TruckFormState extends ConsumerState<_TruckForm> {
  final _form = GlobalKey<FormState>();
  late final _number = TextEditingController(text: widget.truck?.number);
  late final _capacity = TextEditingController(text: widget.truck == null ? '' : '${widget.truck!.capacityTonnes}');
  late VehicleType _type = widget.truck?.vehicleType ?? VehicleType.openBody;
  bool _busy = false;
  AppException? _error;

  @override
  void dispose() {
    _number.dispose();
    _capacity.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(orgApiProvider).saveTruck(widget.truck?.id, _number.text.trim().toUpperCase(), _type, num.parse(_capacity.text.trim()));
      _refreshFleet(ref);
      if (mounted) Navigator.pop(context);
    } on AppException catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
        child: Form(
          key: _form,
          child: Column(spacing: Gap.lg, mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.addOrgTruck, style: Theme.of(context).textTheme.titleLarge),
            TextFormField(
              key: const Key('ot-number'),
              controller: _number,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: Inputs.text(FieldLimits.truckNumber),
              decoration: InputDecoration(labelText: '${l.truckNumber} *', errorText: _error?.fieldError('number')),
              validator: (v) => v == null || v.trim().length < 6 ? l.fieldRequired : null,
            ),
            DropdownButtonFormField<VehicleType>(
              initialValue: _type,
              decoration: InputDecoration(labelText: '${l.vehicleType} *'),
              items: [
                for (final v in VehicleType.values.where((v) => v != VehicleType.unknown && v != VehicleType.any))
                  DropdownMenuItem(value: v, child: Text(vehicleLabel(l, v))),
              ],
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            TextFormField(
              key: const Key('ot-capacity'),
              controller: _capacity,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: Inputs.decimal(),
              decoration: InputDecoration(labelText: '${l.capacityTonnes} *', errorText: _error?.fieldError('capacityTonnes')),
              validator: (v) => (num.tryParse(v ?? '') ?? 0) > 0 ? null : l.fieldRequired,
            ),
            if (_error != null && _error!.fields.isEmpty)
              Text(errorMessage(l, _error!), style: TextStyle(color: Theme.of(context).colorScheme.error)),
            PrimaryButton(label: l.save, loading: _busy, onPressed: _save),
          ]),
        ),
      ),
    );
  }
}

/// Truck detail: documents, live location (when on a trip), edit, deactivate.
class OrgTruckScreen extends ConsumerWidget {
  const OrgTruckScreen({super.key, required this.truckId});

  final String truckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final trucks = ref.watch(orgTrucksProvider);
    final t = trucks.value?.where((x) => x.id == truckId).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(t?.number ?? '')),
      body: t == null
          ? AsyncView(value: trucks, onRetry: () => ref.invalidate(orgTrucksProvider), data: (_) => EmptyState(message: l.noTrucksYet))
          : ListView(padding: pagePadding(context), children: [
              SectionTitle(l.vehicleInfo),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CardHeader(t.number, badge: truckStatusChip(context, t.status)),
                  InfoRow(Icons.local_shipping_outlined, '${vehicleLabel(l, t.vehicleType)} · ${Fmt.tonnes(t.capacityTonnes)}'),
                ]),
              ),
              SectionTitle(l.assignedDriver),
              AppCard(child: InfoRow(Icons.person_outline, (t.allocatedDriver?['name'] as String?) ?? l.notAllocated)),
              SectionTitle(l.trackingTitle),
              Card(child: Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.lg), child: _TruckLocation(truckId: t.id))),
              OutlinedButton.icon(
                onPressed: () => _openTripHistory(context, 'TRUCK', t.id, t.number),
                icon: const Icon(Icons.history),
                label: Text(l.viewTripHistory),
              ),
              SectionTitle(l.documents, trailing: _truckDocsChip(context, t)),
              for (final type in _truckDocTypes)
                if (!t.documents.any((d) => d.type == type))
                  Card(child: ListTile(title: Text(docTypeLabel(l, type)), subtitle: Text(l.noDocuments))),
              for (final d in t.documents) DocumentCard(document: d),
              TextButton.icon(
                onPressed: () async {
                  await context.push('${Routes.profileDocument}?orgTruck=${t.id}');
                  ref.invalidate(orgTrucksProvider);
                },
                icon: const Icon(Icons.upload_file),
                label: Text(l.addDocument),
              ),
              const Divider(),
              // "Edit", not "Save" (audit OR4).
              OutlinedButton.icon(onPressed: () => showTruckForm(context, ref, t), icon: const Icon(Icons.edit), label: Text(l.editLoad)),
              const SizedBox(height: Gap.sm),
              OutlinedButton.icon(
                style: destructiveStyle(context),
                // Not while the truck is on a trip; ask first otherwise (audit OR1).
                onPressed: t.status == TruckStatus.onTrip ? null : () async {
                  final ok = await showConfirmSheet(context, title: l.areYouSure, message: t.number, confirmLabel: l.deactivateTruck);
                  if (!ok || !context.mounted) return;
                  if (await _run(context, () => ref.read(orgApiProvider).deactivateTruck(t.id))) {
                    _refreshFleet(ref);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.block),
                label: Text(l.deactivateTruck),
              ),
            ]),
    );
  }
}

class _TruckLocation extends ConsumerWidget {
  const _TruckLocation({required this.truckId, this.loadCode});

  final String truckId;

  /// When set, a position is shown only if the truck is on this load.
  final String? loadCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return FutureBuilder<Map<String, dynamic>>(
      future: ref.read(orgApiProvider).truckLocation(truckId),
      builder: (context, snap) {
        final m = snap.data;
        if (m == null || m['lat'] == null || (loadCode != null && m['loadCode'] != loadCode)) {
          return ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.location_off_outlined), title: Text(l.noLiveLocation));
        }
        final at = DateTime.tryParse('${m['at']}');
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.my_location),
          title: Text('${m['loadCode'] ?? ''} · ${(m['lat'] as num).toStringAsFixed(4)}, ${(m['lng'] as num).toStringAsFixed(4)}'),
          subtitle: at == null ? null : Text(l.lastSeenAt(Fmt.dateTime(at))),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- OR-03/OR-04 drivers + allocation (A-803, A-804)

enum _DriverFilter { all, available, onTrip, unallocated, pendingVerification, offDuty, paused, invited }

/// Registered driver whose account is not verified yet. A cross-cutting filter, not a workflow state.
bool _pendingVerification(Map<String, dynamic> d) => d['allocationStatus'] != 'INVITED' && d['verificationStatus'] != 'VERIFIED';

String _maskedMobile(Object? mobile) {
  final m = '$mobile';
  return m.length < 4 ? m : '+91 XXXXXX${m.substring(m.length - 4)}';
}

Map<String, dynamic>? _allocationOf(List<Map<String, dynamic>> allocations, Object? driverId) =>
    allocations.where((a) => (a['driver'] as Map?)?['id'] == driverId && a['status'] != 'REMOVED').firstOrNull;

/// One workflow state per driver, from what the server sends. `all` is never returned.
_DriverFilter _driverState(Map<String, dynamic> d, Map<String, dynamic>? allocation) {
  if (d['allocationStatus'] == 'INVITED') return _DriverFilter.invited;
  if (d['onTrip'] == true) return _DriverFilter.onTrip;
  if (allocation?['status'] == 'PAUSED') return _DriverFilter.paused;
  if (d['allocationStatus'] == 'UNALLOCATED') return _DriverFilter.unallocated;
  return d['onDuty'] == true ? _DriverFilter.available : _DriverFilter.offDuty;
}

String _driverStateLabel(AppLocalizations l, _DriverFilter f) => switch (f) {
      _DriverFilter.all => l.allItems,
      _DriverFilter.available => l.truckAvailable,
      _DriverFilter.onTrip => l.truckOnTrip,
      _DriverFilter.unallocated => l.notAllocated,
      _DriverFilter.offDuty => l.offDuty,
      _DriverFilter.paused => l.pausedLabel,
      _DriverFilter.invited => l.filterInvited,
      _DriverFilter.pendingVerification => l.filterPendingVerification,
    };

Widget _driverStateChip(BuildContext context, _DriverFilter f) {
  final c = context.statusColors;
  final color = switch (f) {
    _DriverFilter.available => c.success,
    _DriverFilter.onTrip => c.info,
    _DriverFilter.paused || _DriverFilter.invited => c.warning,
    _ => c.neutral,
  };
  return StatusChip(label: _driverStateLabel(AppLocalizations.of(context), f), color: color);
}

/// Verification badge and Trust Score, each clearly named.
Widget _driverTrust(BuildContext context, Map<String, dynamic> d) {
  final l = AppLocalizations.of(context);
  final c = context.statusColors;
  final status = VerificationStatus.values.where((v) => wireName(v) == d['verificationStatus']).firstOrNull;
  final score = d['trustScore'];
  return Wrap(spacing: Gap.sm, runSpacing: Gap.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
    if (status != null)
      StatusChip(
        label: verificationLabel(l, status),
        color: switch (status) {
          VerificationStatus.verified => c.success,
          VerificationStatus.underReview => c.warning,
          VerificationStatus.notVerified => c.error,
          _ => c.neutral,
        },
      ),
    // No made-up 70 when the server sends no score (audit OR5).
    if (score is num)
      Row(mainAxisSize: MainAxisSize.min, children: [
        Flexible(child: Text('${l.trustScore} ', style: Theme.of(context).textTheme.bodySmall)),
        TrustScoreBadge(score: score.toDouble()),
      ]),
  ]);
}

class OrgDriversScreen extends ConsumerStatefulWidget {
  const OrgDriversScreen({super.key});

  @override
  ConsumerState<OrgDriversScreen> createState() => _OrgDriversScreenState();
}

class _OrgDriversScreenState extends ConsumerState<OrgDriversScreen> {
  _DriverFilter _filter = _DriverFilter.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final allocations = ref.watch(orgAllocationsProvider).value ?? const [];
    return Scaffold(
      appBar: _bar(l.navDrivers),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _invite(context, ref),
        icon: const Icon(Icons.person_add_alt),
        label: Text(l.addInviteDriver),
      ),
      body: AsyncView(
        value: ref.watch(orgDriversProvider),
        onRetry: () => ref.invalidate(orgDriversProvider),
        data: (list) {
          if (list.isEmpty) return EmptyState(icon: Icons.people_outline, message: l.noDriversYet);
          final states = [for (final d in list) (d, _driverState(d, _allocationOf(allocations, d['id'])))];
          bool matches((Map<String, dynamic>, _DriverFilter) e, _DriverFilter filter) => switch (filter) {
                _DriverFilter.all => true,
                _DriverFilter.pendingVerification => _pendingVerification(e.$1),
                _ => e.$2 == filter,
              };
          final shown = states
              .where((e) =>
                  matches(e, _filter) &&
                  '${e.$1['name']} ${e.$1['mobile'] ?? ''} ${e.$1['truckNumber'] ?? ''}'.toLowerCase().contains(_query))
              .toList()
            // Registered drivers first; invitations not yet accepted are listed separately below them.
            ..sort((a, b) => (a.$2 == _DriverFilter.invited ? 1 : 0) - (b.$2 == _DriverFilter.invited ? 1 : 0));
          final firstInvited = shown.where((e) => e.$2 == _DriverFilter.invited).firstOrNull;
          return AppRefreshIndicator(
            onRefresh: () async => _refreshFleet(ref),
            child: ListView(padding: pagePadding(context, bottom: 88), children: [
              Text(l.addInviteHint, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: Gap.md),
              SearchField(hint: l.searchDrivers, onChanged: (v) => setState(() => _query = v)),
              FilterTabs<_DriverFilter>(
                options: [
                  for (final f in _DriverFilter.values)
                    (f, _driverStateLabel(l, f), states.where((e) => matches(e, f)).length),
                ],
                selected: _filter,
                onSelected: (f) => setState(() => _filter = f),
              ),
              if (shown.isEmpty) EmptyState(icon: Icons.search_off, message: l.noMatches),
              for (final (d, state) in shown) ...[
                if (firstInvited != null && identical(d, firstInvited.$1)) SectionTitle(l.invitedSection),
                AppCard(
                  onTap: state == _DriverFilter.invited
                      ? null
                      : () => _driverSheet(context, ref, d, _allocationOf(allocations, d['id'])),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CardHeader('${d['name']}', badge: _driverStateChip(context, state)),
                    if (d['mobile'] != null) InfoRow(Icons.phone_outlined, _maskedMobile(d['mobile'])),
                    if (state == _DriverFilter.invited)
                      InfoRow(Icons.hourglass_empty, l.invitedLabel)
                    else ...[
                      InfoRow(Icons.local_shipping_outlined, (d['truckNumber'] as String?) ?? l.notAllocated),
                      const SizedBox(height: Gap.sm),
                      _driverTrust(context, d),
                      TextButton(
                        onPressed: () => _driverSheet(context, ref, d, _allocationOf(allocations, d['id'])),
                        child: Text(l.viewDriverDetails),
                      ),
                    ],
                  ]),
                ),
              ],
            ]),
          );
        },
      ),
    );
  }

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    var name = '';
    var mobile = '';
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.inviteDriver),
        scrollable: true,
        content: Form(
          key: form,
          child: Column(spacing: Gap.lg, mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              key: const Key('inv-name'),
              inputFormatters: Inputs.text(FieldLimits.name),
              decoration: InputDecoration(labelText: '${l.nameLabel} *'),
              onChanged: (v) => name = v,
              validator: (v) => Validators.name(v) ? null : l.nameInvalid,
            ),
            TextFormField(
              key: const Key('inv-mobile'),
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: '${l.mobileLabel} *', prefixText: '+91 ', counterText: ''),
              onChanged: (v) => mobile = v,
              validator: (v) => Validators.mobile(v) ? null : l.mobileInvalid,
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(MaterialLocalizations.of(c).cancelButtonLabel)),
          FilledButton(onPressed: () => Navigator.pop(c, form.currentState!.validate()), child: Text(l.inviteDriver)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    if (await _run(context, () => ref.read(orgApiProvider).invite(name.trim(), mobile.trim()))) _refreshFleet(ref);
  }

  Future<void> _driverSheet(BuildContext context, WidgetRef ref, Map<String, dynamic> d, Map<String, dynamic>? allocation) {
    final l = AppLocalizations.of(context);
    final api = ref.read(orgApiProvider);
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            CardHeader('${d['name']}', badge: _driverStateChip(c, _driverState(d, allocation))),
            Row(children: [
              Expanded(child: Text('+91 ${d['mobile']}')),
              TextButton.icon(
                onPressed: () => launchUrl(Uri(scheme: 'tel', path: '${d['mobile']}')),
                icon: const Icon(Icons.call),
                label: Text(l.callAction),
              ),
            ]),
            _driverTrust(c, d),
            const SizedBox(height: Gap.sm),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(c);
                _openTripHistory(context, 'DRIVER', '${d['id']}', '${d['name']}');
              },
              icon: const Icon(Icons.history),
              label: Text(l.viewTripHistory),
            ),
            const SizedBox(height: Gap.md),
            Text(l.performanceTitle, style: Theme.of(c).textTheme.titleMedium),
            FutureBuilder<Map<String, dynamic>>(
              future: api.performance('${d['id']}'),
              builder: (c, snap) {
                final p = snap.data;
                if (p == null) return const LinearProgressIndicator();
                return Wrap(spacing: 8, runSpacing: 8, children: [
                  Chip(label: Text(l.tripsCount((p['trips'] as num?)?.toInt() ?? 0))),
                  if (p['onTimePct'] != null) Chip(label: Text(l.onTimePct((p['onTimePct'] as num).toInt()))),
                  Chip(label: Text('${l.earnedLabel}: ${Fmt.money((p['earnedInr'] as num?) ?? 0)}')),
                  Chip(label: Text('${l.cancellationsLabel}: ${p['cancellations'] ?? 0}')),
                ]);
              },
            ),
            const Divider(),
            if (allocation == null)
              PrimaryButton(
                label: l.allocateAction,
                icon: Icons.link,
                onPressed: () async {
                  Navigator.pop(c);
                  await _allocate(context, ref, '${d['id']}');
                },
              )
            else ...[
              ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.local_shipping_outlined),
                  title: Text('${(allocation['truck'] as Map?)?['number'] ?? ''}'),
                  subtitle: allocation['status'] == 'PAUSED' ? Text(l.pausedLabel) : null),
              // Pause and remove are blocked while the driver is on a trip; remove asks first (audit OR2).
              if (d['onTrip'] == true) Text(l.notAllowedOnTrip, style: TextStyle(color: Theme.of(c).colorScheme.error)),
              OutlinedButton(
                onPressed: d['onTrip'] == true ? null : () async {
                  Navigator.pop(c);
                  if (await _run(context, () => api.setAllocationStatus('${allocation['id']}', allocation['status'] == 'PAUSED' ? 'ACTIVE' : 'PAUSED'))) {
                    _refreshFleet(ref);
                  }
                },
                child: Text(allocation['status'] == 'PAUSED' ? l.resumeAction : l.pauseAction),
              ),
              const SizedBox(height: Gap.sm),
              OutlinedButton(
                style: destructiveStyle(c),
                onPressed: d['onTrip'] == true ? null : () async {
                  Navigator.pop(c);
                  final ok = await showConfirmSheet(context,
                      title: l.areYouSure, message: '${d['name']} · ${(allocation['truck'] as Map?)?['number'] ?? ''}', confirmLabel: l.removeAllocation);
                  if (!ok || !context.mounted) return;
                  if (await _run(context, () => api.removeAllocation('${allocation['id']}'))) _refreshFleet(ref);
                },
                child: Text(l.removeAllocation),
              ),
            ],
          ]),
        ),
      ),
    );
  }

  Future<void> _allocate(BuildContext context, WidgetRef ref, String driverId) async {
    final l = AppLocalizations.of(context);
    final trucks = (await ref.read(orgTrucksProvider.future))
        .where((t) => t.allocatedDriver == null && t.status != TruckStatus.inactive)
        .toList();
    if (!context.mounted) return;
    final truck = await showModalBottomSheet<Truck>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Text(l.chooseTruck, style: Theme.of(c).textTheme.titleLarge)),
          if (trucks.isEmpty) EmptyState(icon: Icons.local_shipping_outlined, message: l.noTrucksYet),
          for (final t in trucks)
            ListTile(title: Text(t.number), subtitle: Text(vehicleLabel(l, t.vehicleType)), onTap: () => Navigator.pop(c, t)),
        ]),
      ),
    );
    if (truck == null || !context.mounted) return;
    if (await _run(context, () => ref.read(orgApiProvider).allocate(driverId, truck.id))) _refreshFleet(ref);
  }
}

// ---------------------------------------------------------------- OR-05 trips (A-805)

void _openTripHistory(BuildContext context, String by, String id, String title) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _TripHistoryScreen(by: by, id: id, title: title)),
    );

/// Trips of one driver or one truck (`GET /org/trips?by=&id=`).
class _TripHistoryScreen extends ConsumerWidget {
  const _TripHistoryScreen({required this.by, required this.id, required this.title});

  final String by;
  final String id;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: AsyncView(
        value: ref.watch(orgTripsProvider((by, id))),
        skeleton: true,
        onRetry: () => ref.invalidate(orgTripsProvider((by, id))),
        data: (list) => list.isEmpty
            ? EmptyState(icon: Icons.route, message: l.noTrips)
            : ListView(padding: pagePadding(context), children: [for (final t in list) _TripCard(trip: t)]),
      ),
    );
  }
}

enum _TripFilter { all, accepted, inTransit, delivered, cancelled }

bool _isActive(LoadStatus s) => s != LoadStatus.delivered && s != LoadStatus.cancelled;

bool _tripMatches(LoadStatus s, _TripFilter f) => switch (f) {
      _TripFilter.all => true,
      _TripFilter.accepted => const {
          LoadStatus.accepted,
          LoadStatus.amountNegotiation,
          LoadStatus.waitingForPickup,
          LoadStatus.locationReached,
        }.contains(s),
      _TripFilter.inTransit =>
        s == LoadStatus.pickedUp || s == LoadStatus.traveling || s == LoadStatus.arrivedDestination,
      _TripFilter.delivered => s == LoadStatus.delivered,
      _TripFilter.cancelled => s == LoadStatus.cancelled,
    };

String? _driverName(WidgetRef ref, String? id) => id == null
    ? null
    : ref.watch(orgDriversProvider).value?.where((d) => d['id'] == id).firstOrNull?['name'] as String?;

String? _truckNumber(WidgetRef ref, String? id) =>
    ref.watch(orgTrucksProvider).value?.where((t) => t.id == id).firstOrNull?.number;

double _progress(LoadStatus s) => switch (s) {
      LoadStatus.locationReached => 0.35,
      LoadStatus.pickedUp => 0.5,
      LoadStatus.traveling => 0.65,
      LoadStatus.arrivedDestination => 0.85,
      LoadStatus.delivered => 1,
      _ => 0.15,
    };

class _TripCard extends ConsumerWidget {
  const _TripCard({required this.trip});

  final OrgTrip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final load = trip.load;
    final driver = _driverName(ref, trip.driverId);
    final truck = _truckNumber(ref, trip.truckId);
    return AppCard(
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _OrgTripScreen(trip: trip))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CardHeader(load.code, badge: StatusChip.load(context, load.status)),
        InfoRow(Icons.inventory_2_outlined, '${load.goodsType} · ${load.quantity} ${unitLabel(l, load.quantityUnit)}'),
        InfoRow(Icons.route_outlined, '${load.pickupArea} → ${load.dropArea}'),
        if (driver != null) InfoRow(Icons.person_outline, driver),
        if (truck != null) InfoRow(Icons.local_shipping_outlined, truck),
        InfoRow(Icons.schedule, Fmt.dateTime(load.pickupWindowStart)),
        const SizedBox(height: Gap.sm),
        if (load.status != LoadStatus.cancelled)
          LinearProgressIndicator(value: _progress(load.status), minHeight: 6, borderRadius: BorderRadius.circular(6)),
        const SizedBox(height: Gap.sm),
        Row(children: [
          Expanded(
            child: load.paymentStatus == null
                ? const SizedBox.shrink()
                : Align(alignment: Alignment.centerLeft, child: StatusChip.payment(context, load.paymentStatus!)),
          ),
          MoneyText(load.agreedAmountInr),
        ]),
      ]),
    );
  }
}

/// Trip details from the list row; the live position comes from the truck-location endpoint.
class _OrgTripScreen extends ConsumerWidget {
  const _OrgTripScreen({required this.trip});

  final OrgTrip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final load = trip.load;
    final mobile = ref.watch(orgDriversProvider).value?.where((d) => d['id'] == trip.driverId && trip.driverId != null).firstOrNull?['mobile']
        as String?;
    return Scaffold(
      appBar: AppBar(title: Text(l.tripDetails)),
      body: ListView(padding: pagePadding(context), children: [
        SectionTitle(l.tripInfo),
        AppCard(child: CardHeader(load.code, badge: StatusChip.load(context, load.status))),
        SectionTitle(l.pickupDelivery),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            InfoRow(Icons.trip_origin, '${l.pickupLabel}: ${load.pickupArea}'),
            InfoRow(Icons.event_outlined, Fmt.dateTimeYear(load.pickupWindowStart)),
            InfoRow(Icons.location_on_outlined, '${l.dropLabel}: ${load.dropArea}'),
          ]),
        ),
        SectionTitle(l.loadInfo),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            InfoRow(Icons.inventory_2_outlined, '${load.goodsType}${load.description == null ? '' : ' · ${load.description}'}'),
            InfoRow(Icons.scale_outlined, '${load.quantity} ${unitLabel(l, load.quantityUnit)}'),
          ]),
        ),
        SectionTitle(l.assignedDriver),
        AppCard(child: InfoRow(Icons.person_outline, _driverName(ref, trip.driverId) ?? l.notAllocated)),
        SectionTitle(l.assignedTruck),
        AppCard(child: InfoRow(Icons.local_shipping_outlined, _truckNumber(ref, trip.truckId) ?? l.notAllocated)),
        if (trip.truckId != null && _isActive(load.status)) ...[
          SectionTitle(l.trackingTitle),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
              child: _TruckLocation(truckId: trip.truckId!, loadCode: load.code),
            ),
          ),
        ],
        SectionTitle(l.paymentInfo),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.amountLabel, style: Theme.of(context).textTheme.bodySmall),
            MoneyText(load.agreedAmountInr),
            if (load.paymentStatus != null) StatusChip.payment(context, load.paymentStatus!),
          ]),
        ),
        if (mobile != null) ...[
          SectionTitle(l.contactInfo),
          OutlinedButton.icon(
            onPressed: () => launchUrl(Uri(scheme: 'tel', path: mobile)),
            icon: const Icon(Icons.call),
            label: Text(l.callDriver),
          ),
        ],
      ]),
    );
  }
}

class OrgTripsScreen extends ConsumerStatefulWidget {
  const OrgTripsScreen({super.key});

  @override
  ConsumerState<OrgTripsScreen> createState() => _OrgTripsScreenState();
}

class _OrgTripsScreenState extends ConsumerState<OrgTripsScreen> {
  _TripFilter _filter = _TripFilter.all;
  PaymentStatus? _payment;
  String _query = '';
  String _by = 'ALL';
  String? _id;

  Future<void> _export() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await ref.read(orgApiProvider).exportCsv(by: _id == null ? null : _by, id: _id);
      final saved = await FilePicker.saveFile(fileName: 'tranix-trips.csv', bytes: bytes, mimeType: 'text/csv');
      if (saved != null) messenger.showSnackBar(SnackBar(content: Text(l.csvSaved)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final key = (_id == null ? null : _by, _id);
    final drivers = (ref.watch(orgDriversProvider).value ?? const []).where((d) => d['id'] != null).toList();
    final trucks = ref.watch(orgTrucksProvider).value ?? const <Truck>[];
    final options = _by == 'DRIVER'
        ? [for (final d in drivers) DropdownMenuItem<String?>(value: '${d['id']}', child: Text('${d['name']}'))]
        : [for (final t in trucks) DropdownMenuItem<String?>(value: t.id, child: Text(t.number))];
    final labels = {
      _TripFilter.all: l.allItems,
      _TripFilter.accepted: l.filterAccepted,
      _TripFilter.inTransit: l.filterInTransit,
      _TripFilter.delivered: l.loadStatusDelivered,
      _TripFilter.cancelled: l.loadStatusCancelled,
    };
    final trips = ref.watch(orgTripsProvider(key));
    return Scaffold(
      appBar: AppBar(title: Text(l.navTrips), actions: [
        IconButton(tooltip: l.exportCsv, icon: const Icon(Icons.download), onPressed: _export),
        const NotificationBell(),
        const ProfileAvatarButton(),
      ]),
      body: AppRefreshIndicator(
        onRefresh: () async => ref.invalidate(orgTripsProvider(key)),
        child: ListView(padding: pagePadding(context), children: [
          Text(l.viewTripsBy, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: Gap.xs),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'ALL', label: Text(l.allTrips)),
              ButtonSegment(value: 'DRIVER', label: Text(l.assignedDriver)),
              ButtonSegment(value: 'TRUCK', label: Text(l.assignedTruck)),
            ],
            selected: {_by},
            onSelectionChanged: (s) => setState(() {
              _by = s.first;
              _id = null;
            }),
          ),
          if (_by != 'ALL') ...[
            const SizedBox(height: Gap.md),
            DropdownButtonFormField<String?>(
              key: ValueKey('trip-filter-$_by'),
              initialValue: _id,
              isExpanded: true,
              decoration: InputDecoration(labelText: _by == 'DRIVER' ? l.chooseDriver : l.chooseTruck),
              items: [DropdownMenuItem<String?>(value: null, child: Text(l.allItems)), ...options],
              onChanged: (v) => setState(() => _id = v),
            ),
          ],
          const SizedBox(height: Gap.md),
          DropdownButtonFormField<PaymentStatus?>(
            initialValue: _payment,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.paymentLabel),
            items: [
              DropdownMenuItem<PaymentStatus?>(value: null, child: Text(l.allItems)),
              for (final p in PaymentStatus.values.where((p) => p != PaymentStatus.unknown))
                DropdownMenuItem<PaymentStatus?>(value: p, child: Text(StatusChip.payment(context, p).label)),
            ],
            onChanged: (v) => setState(() => _payment = v),
          ),
          const SizedBox(height: Gap.md),
          SearchField(hint: l.searchTrips, onChanged: (v) => setState(() => _query = v)),
          ...trips.when(
            loading: () => [const LoadingSkeleton()],
            error: (e, _) => [ErrorState(error: e, onRetry: () => ref.invalidate(orgTripsProvider(key)))],
            data: (list) {
              if (list.isEmpty) return [EmptyState(icon: Icons.route, message: l.noTrips)];
              final shown = list.where((t) {
                final x = t.load;
                return _tripMatches(x.status, _filter) &&
                    (_payment == null || x.paymentStatus == _payment) &&
                    '${x.code} ${x.goodsType} ${x.pickupArea} ${x.dropArea}'.toLowerCase().contains(_query);
              }).toList();
              return [
                FilterTabs<_TripFilter>(
                  options: [
                    for (final f in _TripFilter.values) (f, labels[f]!, list.where((t) => _tripMatches(t.load.status, f)).length),
                  ],
                  selected: _filter,
                  onSelected: (f) => setState(() => _filter = f),
                ),
                if (shown.isEmpty) EmptyState(icon: Icons.search_off, message: l.noMatches),
                for (final t in shown) _TripCard(trip: t),
              ];
            },
          ),
        ]),
      ),
    );
  }
}
