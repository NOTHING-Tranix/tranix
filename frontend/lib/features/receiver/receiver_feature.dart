import 'dart:typed_data';

import 'package:dio/dio.dart';
import '../shared_shell/welcome_banner.dart';
import '../../core/refresh.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/errors/error_messages.dart';
import '../../core/files/file_picking.dart';
import '../../core/l10n/generated/app_localizations.dart';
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
import '../payments/payments_feature.dart';
import '../shared_shell/tab_screens.dart';
import '../shipper/presentation/shipper_screens.dart' show OtpCodeCard, StatusChipText, TrackingCard;

/// `GET /receiver/loads/{id}`: LoadDetail + receipt.
class ReceiverLoad {
  ReceiverLoad(this.detail, this.receipt, this.canSubmitReceipt);

  factory ReceiverLoad.fromJson(Map<String, dynamic> j) =>
      ReceiverLoad(LoadDetail.fromJson(j), j['receipt'] as Map<String, dynamic>?, j['canSubmitReceipt'] as bool? ?? false);

  final LoadDetail detail;
  final Map<String, dynamic>? receipt;
  final bool canSubmitReceipt;
}

/// Contract §10 (registered receiver).
class ReceiverApi {
  ReceiverApi(this._dio);

  final Dio _dio;

  Dio get dio => _dio;

  Future<List<Map<String, dynamic>>> loads({required bool ongoing}) async => [
        for (final e in (await guardApi(() => _dio.get<List<dynamic>>('/receiver/loads',
                queryParameters: {'scope': ongoing ? 'ONGOING' : 'HISTORY'})))
            .data!)
          e as Map<String, dynamic>,
      ];

  Future<ReceiverLoad> detail(String id) async =>
      ReceiverLoad.fromJson((await guardApi(() => _dio.get<Map<String, dynamic>>('/receiver/loads/$id'))).data!);

  Future<void> receipt(String id, List<String> fileIds, String condition, String? remarks) => guardApi(() => _dio.post<void>(
      '/receiver/loads/$id/receipt',
      data: {'fileIds': fileIds, 'condition': condition, 'remarks': ?remarks}));
}

final receiverApiProvider = Provider<ReceiverApi>((ref) => ReceiverApi(ref.watch(dioProvider)));
final receiverLoadsProvider =
    FutureProvider.autoDispose.family<List<Map<String, dynamic>>, bool>((ref, ongoing) => ref.watchApi(receiverApiProvider).loads(ongoing: ongoing));
final receiverLoadProvider = FutureProvider.autoDispose.family<ReceiverLoad, String>((ref, id) => ref.watchApi(receiverApiProvider).detail(id));

enum _LoadFilter { all, beforePickup, negotiation, inTransit, arrived, delivered, cancelled }

enum _LoadSort { serverOrder, delivery, newest, soonest }

bool _loadMatches(LoadStatus s, _LoadFilter f) => switch (f) {
      _LoadFilter.all => true,
      _LoadFilter.beforePickup => const {
          LoadStatus.notAccepted,
          LoadStatus.accepted,
          LoadStatus.waitingForPickup,
          LoadStatus.locationReached,
        }.contains(s),
      _LoadFilter.negotiation => s == LoadStatus.amountNegotiation,
      _LoadFilter.inTransit => s == LoadStatus.pickedUp || s == LoadStatus.traveling,
      _LoadFilter.arrived => s == LoadStatus.arrivedDestination,
      _LoadFilter.delivered => s == LoadStatus.delivered,
      _LoadFilter.cancelled => s == LoadStatus.cancelled,
    };

/// RC-01 incoming loads (ongoing) / history.
class ReceiverLoadsScreen extends ConsumerStatefulWidget {
  const ReceiverLoadsScreen({super.key, required this.ongoing});

  final bool ongoing;

  @override
  ConsumerState<ReceiverLoadsScreen> createState() => _ReceiverLoadsScreenState();
}

class _ReceiverLoadsScreenState extends ConsumerState<ReceiverLoadsScreen> {
  _LoadFilter _filter = _LoadFilter.all;
  _LoadSort _sort = _LoadSort.serverOrder;
  String _query = '';
  DateTimeRange? _dates;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ongoing = widget.ongoing;
    final filters = {
      _LoadFilter.all: l.histAll,
      if (ongoing) ...{
        _LoadFilter.beforePickup: l.filterAwaitingPickup,
        _LoadFilter.negotiation: l.filterNegotiation,
        _LoadFilter.inTransit: l.filterInTransit,
        _LoadFilter.arrived: l.loadStatusArrivedDestination,
      } else ...{
        _LoadFilter.delivered: l.histCompleted,
        _LoadFilter.cancelled: l.histCancelled,
      },
    };
    // No "highest freight" sort: it would reveal amounts of loads the receiver does not pay for.
    final sorts = {
      _LoadSort.serverOrder: l.sortDefault,
      if (ongoing) _LoadSort.delivery: l.sortDelivery,
      _LoadSort.newest: l.sortNewest,
      if (ongoing) _LoadSort.soonest: l.sortSoonest,
    };
    return Scaffold(
      appBar: AppBar(title: Text(ongoing ? l.incomingLoads : l.navLoadHistory), actions: const [NotificationBell(), ProfileAvatarButton()]),
      body: AsyncView(
        value: ref.watch(receiverLoadsProvider(ongoing)),
        skeleton: true,
        onRetry: () => ref.invalidate(receiverLoadsProvider(ongoing)),
        data: (list) {
          final all = [for (final m in list) (LoadSummary.fromJson(m), DateTime.tryParse('${m['deliveryEta']}'))];
          final shown = all
              .where((e) =>
                  _loadMatches(e.$1.status, _filter) &&
                  DateRangeButton.contains(_dates, e.$1.pickupWindowStart) &&
                  '${e.$1.code} ${e.$1.goodsType} ${e.$1.pickupArea} ${e.$1.dropArea}'.toLowerCase().contains(_query))
              .toList();
          final far = DateTime(9999);
          switch (_sort) {
            case _LoadSort.serverOrder:
              break;
            case _LoadSort.delivery:
              shown.sort((a, b) => (a.$2 ?? far).compareTo(b.$2 ?? far));
            case _LoadSort.newest:
              shown.sort((a, b) => b.$1.pickupWindowStart.compareTo(a.$1.pickupWindowStart));
            case _LoadSort.soonest:
              shown.sort((a, b) => a.$1.pickupWindowStart.compareTo(b.$1.pickupWindowStart));
          }
          return AppRefreshIndicator(
            onRefresh: () async => ref.invalidate(receiverLoadsProvider(ongoing)),
            child: ListView(padding: pagePadding(context), children: [
              if (ongoing) const ModuleWelcomeBanner(),
              if (list.isEmpty)
                EmptyState(icon: Icons.inventory_2_outlined, message: ongoing ? l.noIncomingLoads : l.noLoads)
              else ...[
                if (ongoing) Text(l.incomingLoadsHint, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: Gap.md),
                Row(children: [
                  Expanded(child: SearchField(hint: l.searchLoads, onChanged: (v) => setState(() => _query = v))),
                  PopupMenuButton<_LoadSort>(
                    tooltip: l.sortBy,
                    icon: const Icon(Icons.sort),
                    initialValue: _sort,
                    onSelected: (v) => setState(() => _sort = v),
                    itemBuilder: (_) => [for (final e in sorts.entries) PopupMenuItem(value: e.key, child: Text(e.value))],
                  ),
                ]),
                if (!ongoing) DateRangeButton(value: _dates, onChanged: (v) => setState(() => _dates = v)),
                FilterTabs<_LoadFilter>(
                  options: [for (final e in filters.entries) (e.key, e.value, all.where((x) => _loadMatches(x.$1.status, e.key)).length)],
                  selected: _filter,
                  onSelected: (f) => setState(() => _filter = f),
                ),
                if (shown.isEmpty) EmptyState(icon: Icons.search_off, message: l.noMatches),
                for (final (s, eta) in shown) _IncomingCard(load: s, eta: ongoing ? eta : null),
              ],
            ]),
          );
        },
      ),
    );
  }
}

class _IncomingCard extends StatelessWidget {
  const _IncomingCard({required this.load, this.eta});

  final LoadSummary load;
  final DateTime? eta;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    void open() => context.push(Routes.receiverLoad(load.id));
    final (label, icon) = switch (load.status) {
      LoadStatus.arrivedDestination => (l.actionShowOtp, Icons.password),
      LoadStatus.pickedUp || LoadStatus.traveling => (l.actionTrack, Icons.location_on_outlined),
      _ => (l.actionViewDetails, Icons.chevron_right),
    };
    return AppCard(
      onTap: open,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CardHeader(load.code, badge: StatusChip.load(context, load.status)),
        InfoRow(Icons.inventory_2_outlined, '${load.goodsType} · ${load.quantity} ${unitLabel(l, load.quantityUnit)}'),
        InfoRow(Icons.trip_origin, '${l.pickupLabel}: ${load.pickupArea}'),
        InfoRow(Icons.location_on_outlined, '${l.dropLabel}: ${load.dropArea}'),
        InfoRow(Icons.event_outlined,
            '${l.pickupTimeLabel}: ${eta == null ? Fmt.dateTimeYear(load.pickupWindowStart) : Fmt.dateTime(load.pickupWindowStart)}'),
        if (eta != null) InfoRow(Icons.schedule, l.expectedDelivery(Fmt.dateTime(eta!))),
        const SizedBox(height: Gap.md),
        OutlinedButton.icon(onPressed: open, icon: Icon(icon), label: Text(label)),
      ]),
    );
  }
}

/// RC-02 load detail: timeline, driver, live tracking, delivery OTP card, receipt, payment (if the receiver pays).
class ReceiverLoadScreen extends ConsumerWidget {
  const ReceiverLoadScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(receiverLoadProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(value.value?.detail.code ?? l.loadDetails)),
      body: AsyncView(
        value: value,
        onRetry: () => ref.invalidate(receiverLoadProvider(id)),
        data: (r) {
          final d = r.detail;
          final pays = d.freightPaidBy == FreightPayer.receiver;
          final delivered = d.timeline.where((t) => t.status == LoadStatus.delivered).lastOrNull;
          return AppRefreshIndicator(
            onRefresh: () async => ref.invalidate(receiverLoadProvider(id)),
            child: ListView(padding: pagePadding(context), children: [
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CardHeader(d.code, badge: StatusChip.load(context, d.status)),
                  InfoRow(Icons.inventory_2_outlined, '${d.goodsType} · ${d.quantity} ${unitLabel(l, d.quantityUnit)}'),
                  if (d.description != null) InfoRow(Icons.notes, d.description!),
                  InfoRow(Icons.storefront_outlined, '${l.sender}: ${d.senderName}'),
                  const Divider(),
                  InfoRow(Icons.trip_origin, '${l.pickupLabel}: ${d.pickupArea}'),
                  InfoRow(Icons.event_outlined, Fmt.dateTime(d.pickupWindowStart)),
                  InfoRow(Icons.location_on_outlined, '${l.dropLabel}: ${d.dropArea}'),
                  if (delivered != null)
                    InfoRow(Icons.check_circle_outline, l.deliveredAt(Fmt.dateTime(delivered.at)))
                  else if (d.deliveryEta != null && d.status != LoadStatus.cancelled)
                    InfoRow(Icons.schedule, l.expectedDelivery(Fmt.dateTime(d.deliveryEta!))),
                  const Divider(),
                  InfoRow(Icons.payments_outlined,
                      '${l.freightPaidByLine}: ${pays ? d.receiverName : d.senderName}${pays ? ' · ${Fmt.money(d.agreedAmountInr)}' : ''}'),
                  if (d.timeline.isNotEmpty) InfoRow(Icons.history, l.createdOn(Fmt.dateOnly(d.timeline.first.at.toLocal()))),
                ]),
              ),
              if (d.driver != null) _AssignedDriver(driver: d.driver!),
              if (pays && d.revisions.isNotEmpty) ...[
                SectionTitle(l.rateHistory),
                for (final x in d.revisions)
                  AppCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      MoneyText(x.requestedAmountInr),
                      Text(x.reason),
                      Text(Fmt.dateTime(x.createdAt), style: Theme.of(context).textTheme.bodySmall),
                    ]),
                  ),
              ],
              if (d.status == LoadStatus.arrivedDestination)
                OtpCodeCard(loadId: d.id, title: l.deliveryOtpTitle, hint: l.shareAfterChecking),
              if (d.driver != null && d.status != LoadStatus.delivered && d.status != LoadStatus.cancelled) TrackingCard(loadId: d.id),
              if (d.payment != null) PaymentCard(load: d),
              if (r.receipt != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long),
                    title: Text(l.receiptSubmitted),
                    subtitle: Text([
                      r.receipt!['condition'] == 'FULL' ? l.conditionFull : l.conditionDamage,
                      if (r.receipt!['remarks'] != null) '${r.receipt!['remarks']}',
                    ].join(' · ')),
                  ),
                ),
              if (r.canSubmitReceipt) _ReceiptForm(load: d),
              SectionTitle(l.timeline),
              AppCard(
                child: Column(children: [
                  for (var i = 0; i < d.timeline.length; i++)
                    _TimelineStep(entry: d.timeline[i], first: i == 0, last: i == d.timeline.length - 1),
                ]),
              ),
            ]),
          );
        },
      ),
    );
  }
}

/// One step of the delivery timeline; the latest step is highlighted.
class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.entry, required this.first, required this.last});

  final TimelineEntry entry;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final line = theme.colorScheme.outlineVariant;
    Widget bar(bool hidden) => Expanded(child: Container(width: 2, color: hidden ? Colors.transparent : line));
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 24,
          child: Column(children: [
            bar(first),
            Icon(last ? Icons.radio_button_checked : Icons.check_circle, size: 18, color: theme.colorScheme.primary),
            bar(last),
          ]),
        ),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Gap.sm),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              StatusChipText(status: entry.status),
              Text(Fmt.dateTime(entry.at), style: theme.textTheme.bodySmall),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// Driver on this load, with a clearly labelled call button.
class _AssignedDriver extends StatelessWidget {
  const _AssignedDriver({required this.driver});

  final LoadDriver driver;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(l.assignedDriverTitle),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            CircleAvatar(
              backgroundImage: driver.photoUrl == null ? null : NetworkImage(driver.photoUrl!),
              child: driver.photoUrl == null ? const Icon(Icons.person) : null,
            ),
            const SizedBox(width: Gap.md),
            Expanded(child: Text(driver.name, style: Theme.of(context).textTheme.titleMedium)),
          ]),
          InfoRow(Icons.local_shipping_outlined, '${l.vehicleRegNumber}: ${driver.truckNumber}'),
          InfoRow(Icons.category_outlined, vehicleLabel(l, driver.vehicleType)),
          TrustScoreLine(score: driver.trustScore),
          OutlinedButton.icon(
            onPressed: () => launchUrl(Uri(scheme: 'tel', path: driver.mobile)),
            icon: const Icon(Icons.call),
            label: Text(l.callDriver),
          ),
        ]),
      ),
    ]);
  }
}

class _ReceiptForm extends ConsumerStatefulWidget {
  const _ReceiptForm({required this.load});

  final LoadDetail load;

  @override
  ConsumerState<_ReceiptForm> createState() => _ReceiptFormState();
}

class _ReceiptFormState extends ConsumerState<_ReceiptForm> {
  final _photos = <PickedUpload>[];
  final _uploaded = <PickedUpload, String>{};
  String _condition = 'FULL';
  String? _issue;
  final _remarks = TextEditingController();
  late final _expected = TextEditingController(text: '${widget.load.quantity}');
  final _received = TextEditingController();
  final _damagedQty = TextEditingController();
  bool _busy = false;
  bool _checked = false;
  String? _error;

  bool get _damaged => _condition == 'SHORTAGE_DAMAGE';

  @override
  void dispose() {
    for (final c in [_remarks, _expected, _received, _damagedQty]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _add(PickSource source) async {
    final f = await const FilePicking().pick(source);
    if (f != null && mounted) setState(() => _photos.add(f));
  }

  /// The contract has one remarks text, so the issue fields are written into it (English, read by support).
  String? _composeRemarks() {
    final text = _remarks.text.trim();
    if (!_damaged) return text.isEmpty ? null : text;
    final unit = widget.load.quantityUnit.name;
    String qty(String label, TextEditingController c) => c.text.trim().isEmpty ? '' : '$label: ${c.text.trim()} $unit. ';
    final out = 'Issue: $_issue. ${qty('Expected', _expected)}${qty('Received', _received)}${qty('Damaged', _damagedQty)}$text';
    return out.length > 500 ? out.substring(0, 500) : out;
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (_damaged && (_issue == null || _remarks.text.trim().isEmpty)) {
      setState(() => _checked = true);
      return;
    }
    final ok = await showConfirmSheet(context,
        title: l.confirmReceiptTitle, message: l.confirmReceiptBody, confirmLabel: l.confirmDeliveryAction);
    if (!ok || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final api = ref.read(receiverApiProvider);
      // Upload over a snapshot of the list, and reuse ids from an earlier partial attempt (audit RC1, RC2).
      final ids = <String>[];
      for (final p in List.of(_photos)) {
        ids.add(_uploaded[p] ??= await uploadFile(api.dio, p));
      }
      await api.receipt(widget.load.id, ids, _condition, _composeRemarks());
      ref.invalidate(receiverLoadProvider(widget.load.id));
      messenger.showSnackBar(SnackBar(content: Text(l.receiptSent)));
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _thumbnail(AppLocalizations l, int i) {
    return Stack(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          Uint8List.fromList(_photos[i].bytes),
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          semanticLabel: _photos[i].name,
          errorBuilder: (_, _, _) => const SizedBox.square(dimension: 96, child: Icon(Icons.image_outlined)),
        ),
      ),
      Positioned(
        right: 0,
        top: 0,
        child: IconButton.filledTonal(
          tooltip: l.removePhoto,
          iconSize: 16,
          icon: const Icon(Icons.close),
          onPressed: _busy ? null : () => setState(() => _photos.removeAt(i)),
        ),
      ),
    ]);
  }

  Widget _upload(IconData icon, String label, PickSource source) => Expanded(
        child: OutlinedButton(
          onPressed: _busy || _photos.length >= 5 ? null : () => _add(source),
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(Gap.sm)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon), Text(label, textAlign: TextAlign.center)]),
        ),
      );

  Widget _choice(String value, IconData icon, Color color, String title, String body) {
    final selected = _condition == value;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: selected ? scheme.primaryContainer : null,
      child: ListTile(
        selected: selected,
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text(body),
        trailing: Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
        onTap: _busy
            ? null
            : () => setState(() {
                  _condition = value;
                  _checked = false;
                }),
      ),
    );
  }

  Widget _quantity(Key key, String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(top: Gap.md),
        child: TextField(
          key: key,
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: Inputs.decimal(),
          decoration: InputDecoration(labelText: label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = context.statusColors;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.receiptTitle, style: theme.textTheme.titleLarge),
        Text(l.receiptExplain, style: theme.textTheme.bodySmall),
        const SizedBox(height: Gap.md),
        Text('${l.proofTitle} *', style: theme.textTheme.titleSmall),
        Text(l.receiptPhotos, style: theme.textTheme.bodySmall),
        const SizedBox(height: Gap.sm),
        Row(children: [
          _upload(Icons.photo_camera_outlined, l.takePhoto, PickSource.camera),
          const SizedBox(width: Gap.sm),
          _upload(Icons.photo_outlined, l.chooseGallery, PickSource.gallery),
        ]),
        if (_photos.isNotEmpty) ...[
          const SizedBox(height: Gap.sm),
          Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [for (var i = 0; i < _photos.length; i++) _thumbnail(l, i)]),
        ],
        Text(l.photoCount(_photos.length), style: theme.textTheme.bodySmall),
        const SizedBox(height: Gap.lg),
        Text(l.conditionQuestion, style: theme.textTheme.titleSmall),
        _choice('FULL', Icons.check_circle_outline, c.success, l.conditionFull, l.conditionFullDesc),
        _choice('SHORTAGE_DAMAGE', Icons.warning_amber, c.warning, l.conditionDamage, l.conditionDamageDesc),
        if (_damaged) ...[
          const SizedBox(height: Gap.sm),
          Text('${l.issueType} *'),
          Wrap(spacing: Gap.sm, children: [
            // The value is the English word stored in the remarks.
            for (final (value, label) in [('Shortage', l.issueShortage), ('Damaged goods', l.issueDamaged), ('Both', l.issueBoth)])
              ChoiceChip(label: Text(label), selected: _issue == value, onSelected: (_) => setState(() => _issue = value)),
          ]),
          if (_checked && _issue == null) Text(l.fieldRequired, style: TextStyle(color: theme.colorScheme.error)),
          _quantity(const Key('qty-expected'), '${l.expectedQty} (${unitLabel(l, widget.load.quantityUnit)})', _expected),
          _quantity(const Key('qty-received'), l.receivedQty, _received),
          _quantity(const Key('qty-damaged'), l.damagedQty, _damagedQty),
        ],
        const SizedBox(height: Gap.md),
        TextField(
          key: const Key('receipt-remarks'),
          controller: _remarks,
          // Shorter with an issue: the quantities share the 500-character remarks field.
          maxLength: _damaged ? 350 : 500,
          minLines: 2,
          maxLines: 4,
          onChanged: (_) {
            if (_checked) setState(() {});
          },
          decoration: InputDecoration(
            labelText: _damaged ? '${l.issueDescription} *' : l.extraRemarks,
            hintText: _damaged ? null : l.extraRemarksHint,
            errorText: _damaged && _checked && _remarks.text.trim().isEmpty ? l.remarksRequired : null,
          ),
        ),
        if (_error != null) Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        if (_photos.isEmpty) Text(l.photoRequired, style: theme.textTheme.bodySmall),
        const SizedBox(height: Gap.sm),
        PrimaryButton(label: l.confirmDeliveryAction, loading: _busy, onPressed: _photos.isEmpty ? null : _submit),
      ]),
    );
  }
}
