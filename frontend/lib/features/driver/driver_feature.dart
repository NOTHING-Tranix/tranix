import 'dart:async';

import '../shared_shell/welcome_banner.dart';
import '../../core/refresh.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/app_exception.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/location/duty_location.dart';
import '../../core/network/interceptors.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/field_limits.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../../shared/labels.dart';
import '../../shared/models/models.dart';
import '../notifications/notifications_feature.dart';
import '../profile/application/profile_providers.dart';
import '../profile/presentation/labels.dart';
import '../shared_shell/tab_screens.dart' show ProfileAvatarButton;

/// Contract §8 (driver fleet parts).
class DriverApi {
  DriverApi(this._dio);

  final Dio _dio;

  Future<DriverHome> home() async =>
      DriverHome.fromJson((await guardApi(() => _dio.get<Map<String, dynamic>>('/driver/home'))).data!);

  /// Going on duty also sends the phone's position, so nearby loads are suggested before any trip.
  Future<void> setDuty(bool onDuty, {double? lat, double? lng}) =>
      guardApi(() => _dio.put<void>('/driver/duty', data: {'onDuty': onDuty, 'lat': ?lat, 'lng': ?lng}));

  Future<Truck?> truck() async {
    final res = await guardApi(() => _dio.get<dynamic>('/driver/truck'));
    return res.data is Map<String, dynamic> ? Truck.fromJson(res.data as Map<String, dynamic>) : null;
  }

  Future<Truck> saveTruck({required bool create, required String number, required VehicleType type, required num capacity}) async {
    final body = {'number': number, 'vehicleType': wireName(type), 'capacityTonnes': capacity};
    final res = await guardApi(() => create
        ? _dio.post<Map<String, dynamic>>('/driver/truck', data: body)
        : _dio.put<Map<String, dynamic>>('/driver/truck', data: body));
    return Truck.fromJson(res.data!);
  }

  Future<List<Invitation>> invitations() async {
    final res = await guardApi(() => _dio.get<List<dynamic>>('/driver/invitations'));
    return res.data!.map((e) => Invitation.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> respond(String id, bool accept) =>
      guardApi(() => _dio.post<void>('/driver/invitations/$id/${accept ? 'accept' : 'reject'}'));
}

final driverApiProvider = Provider<DriverApi>((ref) => DriverApi(ref.watch(dioProvider)));
final driverHomeProvider = FutureProvider.autoDispose<DriverHome>((ref) => ref.watchApi(driverApiProvider).home());
final invitationsProvider = FutureProvider.autoDispose<List<Invitation>>((ref) => ref.watchApi(driverApiProvider).invitations());
final driverTruckProvider = FutureProvider.autoDispose<Truck?>((ref) => ref.watchApi(driverApiProvider).truck());

String truckStatusLabel(AppLocalizations l, TruckStatus s) => switch (s) {
      TruckStatus.available => l.truckAvailable,
      TruckStatus.allocated => l.truckAllocated,
      TruckStatus.onTrip => l.truckOnTrip,
      TruckStatus.documentsPending => l.truckDocumentsPending,
      TruckStatus.inactive => l.truckInactive,
      TruckStatus.unknown => l.statusUnknown,
    };

Widget truckStatusChip(BuildContext context, TruckStatus s) {
  final c = context.statusColors;
  final color = switch (s) {
    TruckStatus.available => c.success,
    TruckStatus.allocated || TruckStatus.onTrip => c.info,
    TruckStatus.documentsPending => c.warning,
    _ => c.neutral,
  };
  return StatusChip(label: truckStatusLabel(AppLocalizations.of(context), s), color: color);
}

/// D-37: on duty with no trip → keep the location current; otherwise stop (trip tracking takes over on a trip).
/// Never asks for permission here — only when the driver switches duty on.
Future<void> syncDutyLocation(WidgetRef ref, DriverHome h, String notificationTitle) async {
  final duty = ref.read(dutyLocationProvider);
  if (!h.onDuty || h.currentLoadId != null) {
    await duty.stop();
    return;
  }
  if (duty.running) return;
  try {
    final p = await Geolocator.checkPermission();
    if (p == LocationPermission.always || p == LocationPermission.whileInUse) {
      await duty.start(notificationTitle: notificationTitle);
    }
  } catch (_) {
    // no location service: matching keeps the position sent when duty was switched on
  }
}

void _refreshDriver(WidgetRef ref) {
  ref.invalidate(driverHomeProvider);
  ref.invalidate(invitationsProvider);
  ref.invalidate(driverTruckProvider);
  ref.invalidate(meProvider);
}

/// DR-01 Driver home: duty switch, truck, wallet or Org, current trip, suggestions count, expiring documents,
/// invitation banner.
class DriverHomeScreen extends ConsumerWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final home = ref.watch(driverHomeProvider);
    ref.listen(driverHomeProvider, (_, next) {
      final h = next.value;
      if (h != null) unawaited(syncDutyLocation(ref, h, l.dutyLocationNotice));
    });
    final invitations = ref.watch(invitationsProvider).value ?? const <Invitation>[];
    return Scaffold(
      appBar: AppBar(title: Text(l.navHome), actions: const [NotificationBell(), ProfileAvatarButton()]),
      body: AppRefreshIndicator(
        onRefresh: () async => _refreshDriver(ref),
        child: AsyncView(
          value: home,
          onRetry: () => _refreshDriver(ref),
          data: (h) => ListView(
            padding: pagePadding(context),
            children: [
              const ModuleWelcomeBanner(),
              for (final inv in invitations) InvitationCard(invitation: inv),
              const HomeNotificationCards(),
              _DutyTile(onDuty: h.onDuty),
              if (h.currentLoadId != null)
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.route),
                    title: Text(l.openTrip),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('${Routes.driver}/trip'),
                  ),
                ),
              AppCard(
                onTap: () => context.go('${Routes.driver}/suggestions'),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  InfoRow(Icons.list_alt, l.suggestionsAvailable(h.suggestionsCount)),
                  const SizedBox(height: Gap.sm),
                  OutlinedButton(onPressed: () => context.go('${Routes.driver}/suggestions'), child: Text(l.viewSuggestions)),
                ]),
              ),
              _TruckCard(truck: h.truck, orgName: h.orgName),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(h.orgName == null ? l.walletBalance : l.roleOrganization, style: Theme.of(context).textTheme.bodySmall),
                  if (h.orgName == null) ...[
                    MoneyText(h.walletBalanceInr ?? 0, large: true),
                    Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [
                      FilledButton.tonal(onPressed: () => context.push(Routes.wallet), child: Text(l.topUp)),
                      TextButton(onPressed: () => context.push(Routes.wallet), child: Text(l.transactionHistory)),
                    ]),
                  ] else
                    Text(h.orgName!, style: Theme.of(context).textTheme.titleMedium),
                  TrustScoreLine(score: h.trustScore, onTap: () => context.push(Routes.trustScore)),
                ]),
              ),
              if (h.expiringDocuments.isNotEmpty) ...[
                SectionTitle(l.expiringDocs),
                for (final d in h.expiringDocuments)
                  Card(
                    child: ListTile(
                      leading: Icon(Icons.warning_amber, color: context.statusColors.warning),
                      title: Text(docTypeLabel(l, d.type)),
                      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (d.expiresOn != null) Text(l.expiresOnDate(Fmt.validity(d.expiresOn!))),
                        TextButton(onPressed: () => context.push(Routes.driverLocker), child: Text(l.renewUpload)),
                      ]),
                      onTap: () => context.push(Routes.driverLocker),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Duty switch with a busy state so quick toggles can't race (audit DR10).
class _DutyTile extends ConsumerStatefulWidget {
  const _DutyTile({required this.onDuty});

  final bool onDuty;

  @override
  ConsumerState<_DutyTile> createState() => _DutyTileState();
}

class _DutyTileState extends ConsumerState<_DutyTile> {
  bool _busy = false;

  Future<void> _toggle(bool v) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      Position? here;
      if (v) {
        final prefs = ref.read(sharedPreferencesProvider);
        if (!(prefs.getBool('tranix.locationExplained') ?? false)) {
          final ok = await showConfirmSheet(context,
              title: l.locationExplainTitle, message: l.locationExplainBody, confirmLabel: l.allow);
          if (ok) await prefs.setBool('tranix.locationExplained', true);
        }
        try {
          var p = await Geolocator.checkPermission();
          if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
          if (p == LocationPermission.always || p == LocationPermission.whileInUse) {
            here = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 10));
          }
        } catch (_) {
          // no location: still go on duty; the last known position is used
        }
        // Tell the driver that nearby suggestions may be off without a position (audit DR10).
        if (here == null) messenger.showSnackBar(SnackBar(content: Text(l.locationNotSet)));
      }
      await ref.read(driverApiProvider).setDuty(v, lat: here?.latitude, lng: here?.longitude);
      if (!v) await ref.read(dutyLocationProvider).stop();
      ref.invalidate(driverHomeProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final onDuty = widget.onDuty;
    return Card(
      child: SwitchListTile(
        key: const Key('duty'),
        value: onDuty,
        title: Text(onDuty ? l.onDuty : l.offDuty, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Text(onDuty ? l.onDutyHint : l.goOnDutyHint),
        activeThumbColor: TranixColors.amber,
        onChanged: _busy ? null : _toggle,
      ),
    );
  }
}

class _TruckCard extends StatelessWidget {
  const _TruckCard({required this.truck, required this.orgName});

  final Truck? truck;
  final String? orgName;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = truck;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.local_shipping_outlined),
        title: Text(t == null ? l.noTruckYet : t.number),
        subtitle: t == null
            ? null
            : Text('${vehicleLabel(l, t.vehicleType)} · ${t.capacityTonnes} t'
                '${t.ownedByMe || orgName == null ? '' : '\n${l.truckAssignedBy(orgName!)}'}'),
        trailing: t == null
            ? (orgName == null ? TextButton(onPressed: () => context.push(Routes.driverTruckForm), child: Text(l.addTruck)) : null)
            : truckStatusChip(context, t.status),
        onTap: t != null && t.ownedByMe ? () => context.push(Routes.driverTruckForm) : null,
      ),
    );
  }
}

/// Organization invitation: Accept or Reject only (§16).
class InvitationCard extends ConsumerStatefulWidget {
  const InvitationCard({super.key, required this.invitation});

  final Invitation invitation;

  @override
  ConsumerState<InvitationCard> createState() => _InvitationCardState();
}

class _InvitationCardState extends ConsumerState<InvitationCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final invitation = widget.invitation;
    // One answer at a time: double taps sent two requests and the second failed (audit DR10).
    Future<void> respondNow(bool accept) async {
      setState(() => _busy = true);
      try {
        await ref.read(driverApiProvider).respond(invitation.id, accept);
        _refreshDriver(ref);
      } catch (e) {
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    VoidCallback? respond(bool accept) => _busy ? null : () => respondNow(accept);

    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.invitationFrom(invitation.orgName), style: Theme.of(context).textTheme.titleMedium),
            Text(l.invitedOn(Fmt.dateOnly(invitation.createdAt.toLocal())), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: respond(false), child: Text(l.declineAction))),
              const SizedBox(width: 12),
              Expanded(child: FilledButton(onPressed: respond(true), child: Text(l.accept))),
            ]),
          ],
        ),
      ),
    );
  }
}

/// DR-02 own truck form (owner-drivers only) + truck documents.
class TruckFormScreen extends ConsumerStatefulWidget {
  const TruckFormScreen({super.key});

  @override
  ConsumerState<TruckFormScreen> createState() => _TruckFormScreenState();
}

class _TruckFormScreenState extends ConsumerState<TruckFormScreen> {
  final _form = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _capacity = TextEditingController();
  VehicleType _type = VehicleType.openBody;
  bool _loaded = false;
  bool _exists = false;
  bool _busy = false;
  AppException? _error;

  /// Set when the existing truck couldn't be loaded: the form must not open empty, or Save would create a
  /// second truck instead of updating the first (audit DR5).
  AppException? _loadError;

  @override
  void initState() {
    super.initState();
    _loadTruck();
  }

  void _loadTruck() {
    ref.read(driverApiProvider).truck().then((t) {
      if (t != null) {
        _number.text = t.number;
        _capacity.text = '${t.capacityTonnes}';
        _type = t.vehicleType;
        _exists = true;
      }
      if (mounted) {
        setState(() {
          _loadError = null;
          _loaded = true;
        });
      }
    }).catchError((Object e) {
      if (mounted) setState(() => _loadError = e is AppException ? e : const AppException(kind: AppErrorKind.unknown));
    });
  }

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
      await ref.read(driverApiProvider).saveTruck(
          // Same normalisation as the organisation truck form (audit DR7).
          create: !_exists, number: _number.text.trim().toUpperCase(), type: _type, capacity: num.parse(_capacity.text));
      _refreshDriver(ref);
      if (mounted) setState(() => _exists = true);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).saved)));
    } on AppException catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final truck = ref.watch(driverTruckProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.myTruck)),
      body: _loadError != null
          ? ErrorState(error: _loadError!, onRetry: () {
              setState(() => _loadError = null);
              _loadTruck();
            })
          : !_loaded
          ? const LoadingView()
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    key: const Key('truck-number'),
                    controller: _number,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: Inputs.text(FieldLimits.truckNumber),
                    decoration: InputDecoration(labelText: '${l.vehicleRegNumber} *', errorText: _error?.fieldError('number')),
                    validator: (v) => v == null || v.trim().length < 6 ? l.fieldRequired : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<VehicleType>(
                    initialValue: _type,
                    decoration: InputDecoration(labelText: '${l.bodyType} *', errorText: _error?.fieldError('vehicleType')),
                    items: [
                      for (final v in VehicleType.values.where((v) => v != VehicleType.unknown && v != VehicleType.any))
                        DropdownMenuItem(value: v, child: Text(vehicleLabel(l, v))),
                    ],
                    onChanged: (v) => setState(() => _type = v ?? _type),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('truck-capacity'),
                    controller: _capacity,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: Inputs.decimal(),
                    decoration: InputDecoration(labelText: '${l.loadCapacity} *', errorText: _error?.fieldError('capacityTonnes')),
                    validator: (v) => (num.tryParse(v ?? '') ?? 0) > 0 ? null : l.fieldRequired,
                  ),
                  if (_error != null && _error!.fields.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(errorMessage(l, _error!), style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ),
                  const SizedBox(height: 16),
                  PrimaryButton(label: l.saveVehicle, loading: _busy, onPressed: _save),
                  if (_exists) ...[
                    const Divider(height: 32),
                    Row(children: [
                      Expanded(child: Text(l.truckDocuments, style: Theme.of(context).textTheme.titleMedium)),
                      if (truck != null) truckStatusChip(context, truck.status),
                    ]),
                    AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.truckDocsWhyTitle, style: Theme.of(context).textTheme.titleSmall),
                        Text(l.truckDocsWhy, style: Theme.of(context).textTheme.bodySmall),
                      ]),
                    ),
                    for (final d in truck?.documents ?? const <Document>[])
                      DocumentCard(
                        document: d,
                        onReplace: () => context.push('${Routes.profileDocument}?truck=1&type=${wireName(d.type)}'),
                      ),
                    TextButton.icon(
                      onPressed: () => context.push('${Routes.profileDocument}?truck=1'),
                      icon: const Icon(Icons.add),
                      label: Text(l.addDocument),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

/// DR-02 Locker: all my documents (personal + truck) with status/expiry and replace.
class LockerScreen extends ConsumerWidget {
  const LockerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final mine = ref.watch(verificationProvider);
    final truck = ref.watch(driverTruckProvider).value;
    Widget card(Document d, {bool truckDoc = false}) => DocumentCard(
          document: d,
          onReplace: () => context.push(truckDoc
              ? '${Routes.profileDocument}?truck=1&type=${wireName(d.type)}'
              : '${Routes.profileDocument}?type=${wireName(d.type)}&replace=${d.id}'),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.menuSaved)),
      body: AsyncView(
        value: mine,
        skeleton: true,
        onRetry: () => ref.invalidate(verificationProvider),
        data: (v) {
          final truckDocs = truck != null && truck.ownedByMe ? truck.documents : const <Document>[];
          if (v.documents.isEmpty && truckDocs.isEmpty) {
            return EmptyState(
              icon: Icons.folder_open_outlined,
              message: l.noDocuments,
              action: OutlinedButton(onPressed: () => context.push(Routes.verification), child: Text(l.addDocument)),
            );
          }
          return ListView(
            padding: pagePadding(context),
            children: [
              for (final d in v.documents) card(d),
              if (truckDocs.isNotEmpty) ...[
                SectionTitle(l.truckDocuments),
                for (final d in truckDocs) card(d, truckDoc: true),
              ],
            ],
          );
        },
      ),
    );
  }
}
