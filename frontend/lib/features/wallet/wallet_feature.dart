import 'dart:async';

import '../../core/refresh.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/errors/error_messages.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/interceptors.dart';
import '../../core/providers.dart';
import '../../core/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/field_limits.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../../shared/models/models.dart';
import '../profile/application/profile_providers.dart';

/// Contract §5.
class WalletApi {
  WalletApi(this._dio);

  final Dio _dio;

  Future<Wallet> wallet() async => Wallet.fromJson((await guardApi(() => _dio.get<Map<String, dynamic>>('/wallet'))).data!);

  Future<Paged<WalletTransaction>> transactions({TxnType? type, String? month, int page = 0}) async {
    final res = await guardApi(() => _dio.get<Map<String, dynamic>>('/wallet/transactions', queryParameters: {
          'type': ?(type == null ? null : _wire(type.name)),
          'month': ?month,
          'page': page,
        }));
    return Paged.fromJson(res.data!, WalletTransaction.fromJson);
  }

  Future<TopupLink> topupLink(int amountInr) async => TopupLink.fromJson(
        (await guardApi(() => _dio.post<Map<String, dynamic>>('/wallet/topup-link', data: {'amountInr': amountInr}))).data!,
      );

  Future<Uint8List> statement(String month) async {
    final res = await guardApi(() => _dio.get<List<int>>(
          '/wallet/statement',
          queryParameters: {'month': month},
          options: Options(responseType: ResponseType.bytes),
        ));
    return Uint8List.fromList(res.data!);
  }

  static String _wire(String name) => name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]}').toUpperCase();
}

final walletApiProvider = Provider<WalletApi>((ref) => WalletApi(ref.watch(dioProvider)));

final walletProvider = FutureProvider.autoDispose<Wallet>((ref) => ref.watchApi(walletApiProvider).wallet());

class TxnFilter {
  const TxnFilter({this.type, this.month});

  final TxnType? type;
  final String? month;

  @override
  bool operator ==(Object other) => other is TxnFilter && other.type == type && other.month == month;

  @override
  int get hashCode => Object.hash(type, month);
}

class TxnFilterController extends Notifier<TxnFilter> {
  @override
  TxnFilter build() => const TxnFilter();

  void set(TxnFilter f) => state = f;
}

final txnFilterProvider = NotifierProvider.autoDispose<TxnFilterController, TxnFilter>(TxnFilterController.new);

final transactionsProvider = FutureProvider.autoDispose<Paged<WalletTransaction>>((ref) {
  final f = ref.watch(txnFilterProvider);
  return ref.watchApi(walletApiProvider).transactions(type: f.type, month: f.month);
});

String txnLabel(AppLocalizations l, TxnType t) => switch (t) {
      TxnType.topup => l.txnTopup,
      TxnType.postingCharge => l.txnPostingCharge,
      TxnType.tripCharge => l.txnTripCharge,
      TxnType.refund => l.txnRefund,
      TxnType.adminCredit => l.txnAdminCredit,
      TxnType.unknown => l.statusUnknown,
    };

/// S-08 Wallet: balance, charge, low-balance warning, top-up via the external browser (D-13), transactions.
class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _awaitingPayment = false;
  bool _creatingLink = false;
  Timer? _poll;
  DateTime? _lastRefresh;

  /// Unexpired links by amount: tapping the same chip again reopens the same page instead of asking for a new link.
  final _links = <int, TopupLink>{};

  @override
  void initState() {
    super.initState();
    // A-302: on return from the browser, check GET /wallet up to 3× (5 s apart) and stop as soon as the balance
    // changes. Only one poll runs at a time, so going back and forth to the browser does not stack requests.
    _lifecycle = AppLifecycleListener(onResume: () {
      if (!_awaitingPayment) return;
      _awaitingPayment = false;
      _startPaymentPoll();
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _startPaymentPoll() {
    _poll?.cancel();
    final before = ref.read(walletProvider).value?.balanceInr;
    var tries = 0;
    _refresh(force: true);
    _poll = Timer.periodic(const Duration(seconds: 5), (t) async {
      if (!mounted) return t.cancel();
      tries++;
      ref.invalidate(walletProvider);
      final now = await ref.read(walletProvider.future).then<int?>((w) => w.balanceInr, onError: (Object _) => null);
      if ((now != null && now != before) || tries >= 3) {
        t.cancel();
        if (mounted) _refresh(force: true);
      }
    });
  }

  /// Pull-to-refresh and retries; at most one refresh every 3 s so repeated swipes don't flood the server.
  void _refresh({bool force = false}) {
    final now = DateTime.now();
    if (!force && _lastRefresh != null && now.difference(_lastRefresh!) < const Duration(seconds: 3)) return;
    _lastRefresh = now;
    ref.invalidate(walletProvider);
    ref.invalidate(transactionsProvider);
    ref.invalidate(meProvider);
  }

  Future<void> _topUp(int amount) async {
    if (_creatingLink) return; // one link request at a time
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _creatingLink = true);
    try {
      var link = _links[amount];
      if (link == null || link.expiresAt.isBefore(DateTime.now().add(const Duration(minutes: 1)))) {
        link = await ref.read(walletApiProvider).topupLink(amount);
        _links[amount] = link;
      }
      final ok = await launchUrl(Uri.parse(link.url), mode: LaunchMode.externalApplication);
      _awaitingPayment = ok;
      if (ok) messenger.showSnackBar(SnackBar(content: Text(l.openingPayment)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
    } finally {
      if (mounted) setState(() => _creatingLink = false);
    }
  }

  Future<void> _customAmount() async {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController();
    final amount = await showDialog<int>(
      context: context,
      // Continue only for an amount above 0, instead of closing silently (audit PY3). Min/max top-up limits
      // are a business rule to confirm.
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(l.topUp),
          content: TextField(
            key: const Key('custom-amount'),
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: Inputs.amount(),
            decoration: InputDecoration(labelText: l.otherAmount),
            onChanged: (_) => setState(() {}),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: Text(l.actionCancel)),
            FilledButton(
              onPressed: (int.tryParse(controller.text) ?? 0) > 0 ? () => Navigator.pop(c, int.parse(controller.text)) : null,
              child: Text(l.actionContinue),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (amount != null && amount > 0) await _topUp(amount);
  }

  Future<void> _statement() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final month = ref.read(txnFilterProvider).month ?? _monthKey(DateTime.now());
    try {
      final bytes = await ref.read(walletApiProvider).statement(month);
      final saved = await FilePicker.saveFile(fileName: 'tranix-statement-$month.pdf', bytes: bytes, mimeType: 'application/pdf');
      if (saved != null) messenger.showSnackBar(SnackBar(content: Text(l.statementSaved)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final wallet = ref.watch(walletProvider);
    final chips = ref.watch(publicSettingsProvider).value?.topupChips ?? const [500, 1000, 2000];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.wallet),
        actions: [IconButton(tooltip: l.downloadStatement, icon: const Icon(Icons.download), onPressed: _statement)],
      ),
      body: AppRefreshIndicator(
        onRefresh: () async => _refresh(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AsyncView(
              value: wallet,
              onRetry: _refresh,
              data: (w) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.walletBalance),
                      MoneyText(w.balanceInr, large: true),
                      const SizedBox(height: 4),
                      Text('${l.postingChargeIs(w.postingChargeInr)} · ${l.tripChargeIs(w.tripChargeInr)}'),
                      if (w.lowBalance) ...[
                        const SizedBox(height: 8),
                        Row(children: [
                          Icon(Icons.warning_amber, color: context.statusColors.warning),
                          const SizedBox(width: 8),
                          Expanded(child: Text(l.lowBalanceWarning)),
                        ]),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l.topUp, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final amount in chips)
                  ActionChip(
                    key: Key('chip-$amount'),
                    label: Text(Fmt.money(amount)),
                    onPressed: _creatingLink ? null : () => _topUp(amount),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.edit, size: 18),
                  label: Text(l.otherAmount),
                  onPressed: _creatingLink ? null : _customAmount,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(l.transactions, style: Theme.of(context).textTheme.titleMedium),
            const _Filters(),
            const _TransactionsList(),
          ],
        ),
      ),
    );
  }
}

String _monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

class _Filters extends ConsumerWidget {
  const _Filters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final f = ref.watch(txnFilterProvider);
    final now = DateTime.now();
    final months = [for (var i = 0; i < 6; i++) _monthKey(DateTime(now.year, now.month - i))];
    return Row(
      children: [
        Expanded(
          child: DropdownButton<TxnType?>(
            isExpanded: true,
            value: f.type,
            items: [
              DropdownMenuItem(value: null, child: Text(l.allTypes)),
              for (final t in TxnType.values.where((t) => t != TxnType.unknown))
                DropdownMenuItem(value: t, child: Text(txnLabel(l, t))),
            ],
            onChanged: (t) => ref.read(txnFilterProvider.notifier).set(TxnFilter(type: t, month: f.month)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButton<String?>(
            isExpanded: true,
            value: f.month,
            hint: Text(l.month),
            items: [
              DropdownMenuItem(value: null, child: Text(l.allTypes)),
              for (final m in months) DropdownMenuItem(value: m, child: Text(m)),
            ],
            onChanged: (m) => ref.read(txnFilterProvider.notifier).set(TxnFilter(type: f.type, month: m)),
          ),
        ),
      ],
    );
  }
}

class _TransactionsList extends ConsumerWidget {
  const _TransactionsList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final txns = ref.watch(transactionsProvider);
    final c = context.statusColors;
    return AsyncView(
      value: txns,
      onRetry: () => ref.invalidate(transactionsProvider),
      data: (page) => page.items.isEmpty
          ? Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l.noTransactions)))
          : Column(
              children: [
                for (final t in page.items)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(txnLabel(l, t.type)),
                    subtitle: Text('${t.txnId} · ${Fmt.dateTime(t.at)}'),
                    trailing: Text(
                      '${t.direction == TxnDirection.credit ? '+' : '−'}${Fmt.money(t.amountInr)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: t.direction == TxnDirection.credit ? c.success : c.error,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
