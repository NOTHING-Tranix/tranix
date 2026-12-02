import 'dart:typed_data';

import 'package:dio/dio.dart';
import '../shared_shell/welcome_banner.dart';
import '../../core/refresh.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/error_messages.dart';
import '../../core/files/file_picking.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/interceptors.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../../shared/labels.dart';
import '../../shared/models/models.dart';
import '../notifications/notifications_feature.dart';
import '../payments/payments_feature.dart';
import '../shared_shell/tab_screens.dart';
import '../shipper/presentation/shipper_screens.dart' show DriverBlock, OtpCodeCard, StatusChipText, TrackingCard;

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

enum _LoadFilter { all, beforePickup, inTransit, arrived, delivered, cancelled }

enum _LoadSort { serverOrder, etaSoonest, newest, oldest }

bool _loadMatches(LoadStatus s, _LoadFilter f) => switch (f) {
      _LoadFilter.all => true,
      _LoadFilter.beforePickup => const {
          LoadStatus.notAccepted,
          LoadStatus.accepted,
          LoadStatus.amountNegotiation,
          LoadStatus.waitingForPickup,
          LoadStatus.locationReached,
        }.contains(s),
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ongoing = widget.ongoing;
    final filters = {
      _LoadFilter.all: l.allItems,
      if (ongoing) ...{
        _LoadFilter.beforePickup: l.filterAwaitingPickup,
        _LoadFilter.inTransit: l.filterInTransit,
        _LoadFilter.arrived: l.loadStatusArrivedDestination,
      } else ...{
        _LoadFilter.delivered: l.loadStatusDelivered,
        _LoadFilter.cancelled: l.loadStatusCancelled,
      },
    };
    final sorts = {
      _LoadSort.serverOrder: l.sortDefault,
      if (ongoing) _LoadSort.etaSoonest: l.sortEtaSoonest,
      _LoadSort.newest: l.sortNewest,
      _LoadSort.oldest: l.sortOldest,
    };
    return Scaffold(
      appBar: AppBar(title: Text(ongoing ? l.incomingLoads : l.navHistory), actions: const [NotificationBell(), ProfileAvatarButton()]),
      body: AsyncView(
        value: ref.watch(receiverLoadsProvider(ongoing)),
        onRetry: () => ref.invalidate(receiverLoadsProvider(ongoing)),
        data: (list) {
          final all = [for (final m in list) (LoadSummary.fromJson(m), DateTime.tryParse('${m['deliveryEta']}'))];
          final shown = all
              .where((e) =>
                  _loadMatches(e.$1.status, _filter) &&
                  '${e.$1.code} ${e.$1.goodsType} ${e.$1.pickupArea} ${e.$1.dropArea}'.toLowerCase().contains(_query))
              .toList();
          final far = DateTime(9999);
          switch (_sort) {
            case _LoadSort.serverOrder:
              break;
            case _LoadSort.etaSoonest:
              shown.sort((a, b) => (a.$2 ?? far).compareTo(b.$2 ?? far));
            case _LoadSort.newest:
              shown.sort((a, b) => b.$1.pickupWindowStart.compareTo(a.$1.pickupWindowStart));
            case _LoadSort.oldest:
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
        InfoRow(Icons.route_outlined, '${load.pickupArea} → ${load.dropArea}'),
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
          return AppRefreshIndicator(
            onRefresh: () async => ref.invalidate(receiverLoadProvider(id)),
            child: ListView(padding: pagePadding(context), children: [
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CardHeader(d.code, badge: StatusChip.load(context, d.status)),
                  InfoRow(Icons.inventory_2_outlined, '${d.goodsType} · ${d.quantity} ${unitLabel(l, d.quantityUnit)}'),
                  InfoRow(Icons.route_outlined, '${d.pickupArea} → ${d.dropArea}'),
                  InfoRow(Icons.storefront_outlined, '${l.sender}: ${d.senderName}'),
                  if (d.deliveryEta != null && d.status != LoadStatus.delivered && d.status != LoadStatus.cancelled)
                    InfoRow(Icons.schedule, l.expectedDelivery(Fmt.dateTime(d.deliveryEta!))),
                ]),
              ),
              if (d.driver != null) DriverBlock(driver: d.driver!),
              if (d.status == LoadStatus.arrivedDestination)
                OtpCodeCard(loadId: d.id, title: l.deliveryOtpTitle, hint: l.shareAfterChecking),
              if (d.driver != null && d.status != LoadStatus.delivered && d.status != LoadStatus.cancelled) TrackingCard(loadId: d.id),
              if (d.payment != null) PaymentCard(load: d),
              if (r.receipt != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long),
                    title: Text(l.receiptTitle),
                    subtitle: Text([
                      r.receipt!['condition'] == 'FULL' ? l.conditionFull : l.conditionDamage,
                      if (r.receipt!['remarks'] != null) '${r.receipt!['remarks']}',
                    ].join(' · ')),
                  ),
                ),
              if (r.canSubmitReceipt) _ReceiptForm(loadId: d.id),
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

class _ReceiptForm extends ConsumerStatefulWidget {
  const _ReceiptForm({required this.loadId});

  final String loadId;

  @override
  ConsumerState<_ReceiptForm> createState() => _ReceiptFormState();
}

class _ReceiptFormState extends ConsumerState<_ReceiptForm> {
  final _photos = <PickedUpload>[];
  final _uploaded = <PickedUpload, String>{};
  String _condition = 'FULL';
  final _remarks = TextEditingController();
  bool _busy = false;
  bool _note = false;
  bool _remarksMissing = false;
  String? _error;

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  Future<void> _add(PickSource source) async {
    final f = await const FilePicking().pick(source);
    if (f != null && mounted) setState(() => _photos.add(f));
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (_condition == 'SHORTAGE_DAMAGE' && _remarks.text.trim().isEmpty) {
      setState(() => _remarksMissing = true);
      return;
    }
    final ok = await showConfirmSheet(context,
        title: l.confirmReceiptTitle, message: l.confirmReceiptBody, confirmLabel: l.submitAction);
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
      await api.receipt(widget.loadId, ids, _condition, _remarks.text.trim().isEmpty ? null : _remarks.text.trim());
      ref.invalidate(receiverLoadProvider(widget.loadId));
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final damaged = _condition == 'SHORTAGE_DAMAGE';
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.receiptTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: Gap.sm),
        Text('${l.receiptPhotos} *'),
        Text(l.photoCount(_photos.length), style: theme.textTheme.bodySmall),
        if (_photos.isNotEmpty) ...[
          const SizedBox(height: Gap.sm),
          Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [for (var i = 0; i < _photos.length; i++) _thumbnail(l, i)]),
        ],
        const SizedBox(height: Gap.sm),
        if (_photos.length < 5)
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: _busy ? null : () => _add(PickSource.camera), icon: const Icon(Icons.photo_camera), label: Text(l.camera))),
            const SizedBox(width: Gap.sm),
            Expanded(child: OutlinedButton.icon(onPressed: _busy ? null : () => _add(PickSource.gallery), icon: const Icon(Icons.photo), label: Text(l.gallery))),
          ]),
        const SizedBox(height: Gap.md),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'FULL', label: Text(l.conditionFull)),
            ButtonSegment(value: 'SHORTAGE_DAMAGE', label: Text(l.conditionDamage)),
          ],
          selected: {_condition},
          onSelectionChanged: _busy
              ? null
              : (s) => setState(() {
                    _condition = s.first;
                    _remarksMissing = false;
                  }),
        ),
        const SizedBox(height: Gap.md),
        // Remarks are required for shortage/damage and optional otherwise.
        if (damaged || _note || _remarks.text.isNotEmpty)
          TextField(
            key: const Key('receipt-remarks'),
            controller: _remarks,
            maxLength: 500,
            minLines: 2,
            maxLines: 4,
            onChanged: (_) {
              if (_remarksMissing) setState(() => _remarksMissing = false);
            },
            decoration: InputDecoration(
              labelText: damaged ? '${l.remarksLabel} *' : l.remarksLabel,
              errorText: _remarksMissing ? l.remarksRequired : null,
            ),
          )
        else
          TextButton.icon(onPressed: () => setState(() => _note = true), icon: const Icon(Icons.edit_note), label: Text(l.addNote)),
        if (_error != null) Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        if (_photos.isEmpty) Text(l.photoRequired, style: theme.textTheme.bodySmall),
        const SizedBox(height: Gap.sm),
        PrimaryButton(label: l.submitAction, loading: _busy, onPressed: _photos.isEmpty ? null : _submit),
      ]),
    );
  }
}
