import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router/routes.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/settings_provider.dart';
import '../../../core/utils/field_limits.dart';
import '../../../core/utils/validators.dart';
import '../../support/support_feature.dart' show requestAccountDeletion;
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/models.dart';
import '../../auth/presentation/auth_screens.dart' show MobileField;
import '../../shared_shell/tab_screens.dart' show roleLabel;
import '../application/profile_providers.dart';
import '../data/profile_api.dart';
import 'labels.dart';

void _toast(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

String _err(BuildContext context, Object e) => errorMessage(AppLocalizations.of(context), e);

/// S-05 Profile.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final me = ref.watch(meProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.navProfile)),
      body: AppRefreshIndicator(
        onRefresh: () async => refreshProfile(ref),
        child: AsyncView(
          value: me,
          onRetry: () => refreshProfile(ref),
          data: (m) {
            final licence = m.role == Role.driver
                ? ref.watch(verificationProvider).value?.documents.where((d) => d.type == DocumentType.drivingLicence).firstOrNull
                : null;
            return ListView(
            padding: pagePadding(context),
            children: [
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    _PhotoAvatar(url: m.photoUrl),
                    const SizedBox(width: Gap.lg),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m.name, style: Theme.of(context).textTheme.titleLarge),
                        Text(l.accountKind(roleLabel(l, m.role))),
                        Text('+91 ${m.mobile}', style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: Gap.xs),
                        verificationChip(context, m.verificationStatus),
                      ]),
                    ),
                  ]),
                  // Receivers have no Trust Score (D-29).
                  if (m.role != Role.receiver)
                    TrustScoreLine(key: const Key('trust-badge'), score: m.trustScore, onTap: () => context.push(Routes.trustScore)),
                  const SizedBox(height: Gap.sm),
                  Text(l.profileComplete(m.profileCompletion), style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: Gap.xs),
                  LinearProgressIndicator(value: m.profileCompletion / 100, minHeight: 8, borderRadius: BorderRadius.circular(8)),
                  Text(m.profileCompletion >= 100 ? l.profileAllDone : l.profileMissing, style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
              SectionTitle(l.grpPersonal),
              _group([
                _tile(Icons.person_outline, l.menuPersonal, l.menuPersonalDesc, () => context.push(Routes.profileEdit)),
                _tile(Icons.phone_android, l.menuMobile, l.menuMobileDesc, () => context.push(Routes.profileMobile)),
              ]),
              SectionTitle(m.role == Role.driver ? l.grpVehicle : l.grpDocuments),
              _group([
                if (m.role == Role.driver)
                  _tile(Icons.local_shipping_outlined, l.menuVehicle, l.menuVehicleDesc, () => context.push(Routes.driverTruckForm)),
                _tile(Icons.description_outlined, l.menuDocs, l.menuDocsDesc, () => context.push(Routes.verification)),
                if (m.role == Role.driver)
                  _tile(Icons.folder_shared_outlined, l.menuSaved, l.menuSavedDesc, () => context.push(Routes.driverLocker)),
              ]),
              SectionTitle(l.grpAccount),
              _group([
                _tile(Icons.badge_outlined, l.menuAccount, l.menuAccountDesc, () => context.push(Routes.profileRole)),
                // Verification (documents, review and submit) has its own page.
                KeyedSubtree(
                  key: const Key('verification-card'),
                  child: _tile(
                    Icons.verified_user_outlined,
                    l.menuVerify,
                    [
                      '${verificationLabel(l, m.verificationStatus)} · ${l.overallProgress(m.profileCompletion)}',
                      if (licence != null) '${l.docDrivingLicence}: ${documentState(context, licence).label}',
                    ].join(String.fromCharCode(10)),
                    () => context.push(Routes.verification),
                  ),
                ),
              ]),
              SectionTitle(l.grpPrefs),
              _group([
                _tile(Icons.translate, l.menuLanguage, l.menuLanguageDesc, () => _pickLanguage(context, ref)),
                // Receivers have no wallet (D-25).
                if (m.role != Role.receiver)
                  _tile(Icons.account_balance_wallet_outlined, l.menuWallet, l.menuWalletDesc, () => context.push(Routes.wallet)),
                _tile(Icons.notifications_none, l.menuNotifications, l.menuNotificationsDesc, () => context.push(Routes.notifications)),
              ]),
              const SizedBox(height: Gap.xl),
              OutlinedButton.icon(
                style: destructiveStyle(context),
                onPressed: () async {
                  final ok = await showConfirmSheet(context, title: l.signOutTitle, message: l.signOutBody, confirmLabel: l.actionSignOut);
                  if (ok) await ref.read(sessionProvider.notifier).signOut();
                },
                icon: const Icon(Icons.logout),
                label: Text(l.actionSignOut),
              ),
            ],
            );
          },
        ),
      ),
    );
  }

  static Widget _group(List<Widget> tiles) => Card(clipBehavior: Clip.antiAlias, child: Column(children: tiles));

  static Widget _tile(IconData icon, String title, String description, VoidCallback onTap) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );

  static Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    const names = {Language.en: 'English', Language.ta: 'தமிழ்', Language.hi: 'हिन्दी'};
    final chosen = await showModalBottomSheet<Language>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [for (final e in names.entries) ListTile(title: Text(e.value), onTap: () => Navigator.pop(c, e.key))],
        ),
      ),
    );
    if (chosen == null) return;
    await ref.read(languageProvider.notifier).set(chosen);
    final session = ref.read(sessionProvider);
    if (session is SignedIn) {
      try {
        await ref.read(profileApiProvider).updateMe(name: session.me.name, language: chosen);
        refreshProfile(ref);
      } catch (_) {
        // Local choice still applies; the server copy is updated next time the profile is saved.
      }
    }
  }
}

class _PhotoAvatar extends ConsumerWidget {
  const _PhotoAvatar({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l.addPhoto,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => context.push('${Routes.profileDocument}?type=PHOTO'),
        child: CircleAvatar(
          radius: 32,
          backgroundImage: url == null ? null : NetworkImage(url!),
          child: url == null ? const Icon(Icons.add_a_photo_outlined) : null,
        ),
      ),
    );
  }
}

/// Name, email, language and address (`PUT /me`).
class EditBasicsScreen extends ConsumerStatefulWidget {
  const EditBasicsScreen({super.key});

  @override
  ConsumerState<EditBasicsScreen> createState() => _EditBasicsScreenState();
}

class _EditBasicsScreenState extends ConsumerState<EditBasicsScreen> {
  final _form = GlobalKey<FormState>();
  final _c = {for (final k in ['name', 'email', 'line', 'village', 'district', 'state', 'pin']) k: TextEditingController()};
  bool _loaded = false;
  bool _busy = false;
  AppException? _error;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final api = ref.read(profileApiProvider);
    final me = await api.me();
    final a = await api.address();
    _c['name']!.text = me.name;
    if (a != null) {
      _c['line']!.text = a.line;
      _c['village']!.text = a.village;
      _c['district']!.text = a.district;
      _c['state']!.text = a.state;
      _c['pin']!.text = a.pin;
    }
    if (mounted) setState(() => _loaded = true);
  }

  @override
  void initState() {
    super.initState();
    _load().catchError((Object e) {
      if (mounted) setState(() => _error = e is AppException ? e : null);
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(profileApiProvider).updateMe(
            name: _c['name']!.text.trim(),
            email: _c['email']!.text.trim(),
            language: ref.read(languageProvider),
            address: Address(
              line: _c['line']!.text.trim(),
              village: _c['village']!.text.trim(),
              district: _c['district']!.text.trim(),
              state: _c['state']!.text.trim(),
              pin: _c['pin']!.text.trim(),
            ),
          );
      refreshProfile(ref);
      if (mounted) {
        _toast(context, AppLocalizations.of(context).saved);
        context.pop();
      }
    } on AppException catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String? req(String? v) => v == null || v.trim().isEmpty ? l.fieldRequired : null;
    Widget field(String key, String label, {String? Function(String?)? validator, TextInputType? type, int? max}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          key: Key('f-$key'),
          controller: _c[key],
          keyboardType: type,
          maxLength: max,
          inputFormatters: key == 'pin'
              ? Inputs.digits(FieldLimits.pin)
              : Inputs.text(switch (key) {
                  'name' => FieldLimits.name,
                  'email' => FieldLimits.email,
                  'line' => FieldLimits.address,
                  _ => FieldLimits.place,
                }),
          decoration: InputDecoration(labelText: label, counterText: '', errorText: _error?.fieldError(key == 'name' || key == 'email' ? key : 'address.$key')),
          validator: validator,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.basicDetails)),
      body: !_loaded && _error == null
          ? const LoadingView()
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _RequiredLegend(),
                  field('name', '${l.nameLabel} *', validator: (v) => Validators.name(v) ? null : l.nameInvalid),
                  field('email', l.emailLabel, type: TextInputType.emailAddress,
                      // name@domain.tld, not just any text with "@" (audit PR8).
                      validator: (v) => v == null || v.trim().isEmpty || RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
                          ? null
                          : l.emailInvalid),
                  Text(l.address, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  field('line', '${l.addressLine} *', validator: req),
                  field('village', '${l.village} *', validator: req),
                  field('district', '${l.district} *', validator: req),
                  field('state', '${l.state} *', validator: req),
                  field('pin', '${l.pinCode} *', type: TextInputType.number, max: 6,
                      validator: (v) => Validators.pin(v) ? null : l.pinInvalid),
                  if (_error != null && _error!.fields.isEmpty)
                    Text(_err(context, _error!), style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  const SizedBox(height: 16),
                  PrimaryButton(label: l.save, loading: _busy, onPressed: _save),
                ],
              ),
            ),
    );
  }
}

/// Role-specific fields (`PUT /me/role-profile`, contract §4.1).
class RoleProfileScreen extends ConsumerStatefulWidget {
  const RoleProfileScreen({super.key});

  @override
  ConsumerState<RoleProfileScreen> createState() => _RoleProfileScreenState();
}

class _RoleProfileScreenState extends ConsumerState<RoleProfileScreen> {
  final _form = GlobalKey<FormState>();
  final Map<String, TextEditingController> _c = {};
  final Map<String, String?> _choice = {};
  DateTime? _date;
  bool _loaded = false;
  bool _busy = false;
  AppException? _error;

  TextEditingController c(String k) => _c.putIfAbsent(k, TextEditingController.new);

  /// Set when the saved role profile couldn't be loaded: the form must not open empty, or Save would overwrite
  /// the saved profile with blanks (audit PR2).
  AppException? _loadError;
  bool _dateMissing = false;

  @override
  void initState() {
    super.initState();
    _loadRoleProfile();
  }

  void _loadRoleProfile() {
    ref.read(profileApiProvider).roleProfile().then((data) {
      data.forEach((k, v) {
        if (v is String && !{'accountType', 'idType', 'licenceValidUntil'}.contains(k)) c(k).text = v;
        if (v is List) c(k).text = v.join(', ');
      });
      _choice['accountType'] = data['accountType'] as String?;
      _choice['idType'] = data['idType'] as String?;
      final d = data['licenceValidUntil'];
      if (d is String) _date = DateTime.tryParse(d);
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
    for (final x in _c.values) {
      x.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _body(Role role) {
    String? t(String k) => _c[k]?.text.trim().isEmpty ?? true ? null : _c[k]!.text.trim();
    return switch (role) {
      Role.loadProvider => {'accountType': _choice['accountType'], 'businessName': t('businessName'), 'gstin': t('gstin')},
      Role.farmerNetwork => {
          'networkName': t('networkName'),
          'registrationNumber': t('registrationNumber'),
          'idType': _choice['idType'],
          'idNumber': t('idNumber'),
          'contactPerson': t('contactPerson'),
          'state': t('state'),
          'district': t('district'),
        },
      Role.driver => {
          'licenceNumber': t('licenceNumber'),
          'licenceValidUntil': _date?.toIso8601String().substring(0, 10),
          'vehicleClasses': (t('vehicleClasses') ?? '').split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
          'emergencyContact': t('emergencyContact'),
        },
      Role.organization => {'orgName': t('orgName'), 'contactPerson': t('contactPerson'), 'gstin': t('gstin'), 'pan': t('pan')},
      _ => {'businessName': t('businessName')},
    }..removeWhere((_, v) => v == null);
  }

  Future<void> _save(Role role) async {
    // Licence validity is required for drivers (audit PR4).
    setState(() => _dateMissing = role == Role.driver && _date == null);
    if (!_form.currentState!.validate() || _dateMissing) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(profileApiProvider).saveRoleProfile(_body(role));
      refreshProfile(ref);
      if (mounted) {
        _toast(context, AppLocalizations.of(context).saved);
        context.pop();
      }
    } on AppException catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final role = session is SignedIn ? session.me.role : Role.unknown;
    String? req(String? v) => v == null || v.trim().isEmpty ? l.fieldRequired : null;

    Widget text(String key, String label, {bool required = false, bool caps = false, TextInputType? type, String? Function(String?)? validator}) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            key: Key('rp-$key'),
            controller: c(key),
            keyboardType: type,
            textCapitalization: caps ? TextCapitalization.characters : TextCapitalization.words,
            inputFormatters: type == TextInputType.phone
                ? Inputs.digits(FieldLimits.mobile)
                : Inputs.text(switch (key) {
                    'businessName' || 'networkName' || 'orgName' => FieldLimits.businessName,
                    'contactPerson' => FieldLimits.name,
                    'state' || 'district' => FieldLimits.place,
                    'gstin' => 15,
                    'pan' => 10,
                    'vehicleClasses' => 50,
                    _ => FieldLimits.idNumber, // registration, id and licence numbers
                  }),
            decoration: InputDecoration(labelText: required ? '$label *' : label, counterText: '', errorText: _error?.fieldError(key)),
            validator: validator ?? (required ? req : null),
          ),
        );

    Widget choice(String key, String label, Map<String, String> options) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DropdownButtonFormField<String>(
            key: Key('rp-$key'),
            initialValue: _choice[key],
            decoration: InputDecoration(labelText: '$label *', errorText: _error?.fieldError(key)),
            items: [for (final e in options.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: (v) => setState(() => _choice[key] = v),
            validator: (v) => v == null ? l.fieldRequired : null,
          ),
        );

    // Optional GSTIN / PAN: empty, or the backend's pattern (audit PR3).
    String? Function(String?) optionalId(String type) =>
        (v) => v == null || v.trim().isEmpty || Validators.idNumber(type, v) ? null : l.idNumberInvalid;

    final fields = switch (role) {
      Role.loadProvider => [
          choice('accountType', l.accountType, {'INDIVIDUAL': l.individual, 'BUSINESS': l.business}),
          // Required when the account is a business, as its label says (audit PR11).
          text('businessName', _choice['accountType'] == 'BUSINESS' ? l.businessName : l.businessNameOptional,
              required: _choice['accountType'] == 'BUSINESS'),
          text('gstin', l.gstinOptional, caps: true, validator: optionalId('GSTIN')),
        ],
      Role.farmerNetwork => [
          text('networkName', l.networkName, required: true),
          text('registrationNumber', l.registrationNumber, required: true, caps: true),
          choice('idType', l.idType, {'CIN': 'CIN', 'PAN': 'PAN', 'GSTIN': 'GSTIN'}),
          text('idNumber', l.idNumber, required: true, caps: true,
              validator: (v) => Validators.idNumber(_choice['idType'], v) ? null : l.idNumberInvalid),
          text('contactPerson', l.contactPerson, required: true),
          text('state', l.state, required: true),
          text('district', l.district, required: true),
        ],
      Role.driver => [
          text('licenceNumber', l.licenceNumber, required: true, caps: true),
          MonthYearField(
            label: '${l.licenceValidUntil} *',
            value: _date,
            errorText: _error?.fieldError('licenceValidUntil') ?? (_dateMissing ? l.fieldRequired : null),
            onChanged: (d) => setState(() {
              _date = d;
              _dateMissing = false;
            }),
          ),
          text('vehicleClasses', l.vehicleClasses, required: true, caps: true),
          // Optional, but a real mobile number when given (audit PR4).
          text('emergencyContact', l.emergencyContact, type: TextInputType.phone,
              validator: (v) => v == null || v.trim().isEmpty || Validators.mobile(v) ? null : l.mobileInvalid),
        ],
      Role.organization => [
          text('orgName', l.orgName, required: true),
          text('contactPerson', l.contactPerson, required: true),
          text('gstin', l.gstinOptional, caps: true, validator: optionalId('GSTIN')),
          text('pan', l.panOptional, caps: true, validator: optionalId('PAN')),
        ],
      _ => [text('businessName', l.businessNameOptional)],
    };

    return Scaffold(
      appBar: AppBar(title: Text(l.roleDetails)),
      body: _loadError != null
          ? ErrorState(error: _loadError!, onRetry: () {
              setState(() => _loadError = null);
              _loadRoleProfile();
            })
          : !_loaded
          ? const LoadingView()
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _RequiredLegend(),
                  ...fields,
                  if (_error != null && _error!.fields.isEmpty)
                    Text(_err(context, _error!), style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  const SizedBox(height: 16),
                  PrimaryButton(label: l.save, loading: _busy, onPressed: () => _save(role)),
                ],
              ),
            ),
    );
  }
}

/// A-207: change mobile with OTP to the new number.
class ChangeMobileScreen extends ConsumerStatefulWidget {
  const ChangeMobileScreen({super.key});

  @override
  ConsumerState<ChangeMobileScreen> createState() => _ChangeMobileScreenState();
}

class _ChangeMobileScreenState extends ConsumerState<ChangeMobileScreen> {
  final _form = GlobalKey<FormState>();
  final _mobile = TextEditingController();
  bool _otpSent = false;
  bool _busy = false;
  AppException? _error;

  @override
  void dispose() {
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AppException catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final api = ref.read(profileApiProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.changeMobile)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Locked once the OTP is sent, so the code is verified for the number it was sent to (audit PR7).
            MobileField(controller: _mobile, errorText: _error?.fieldError('mobile'), enabled: !_otpSent),
            if (_otpSent)
              Wrap(spacing: 8, children: [
                TextButton(
                  key: const Key('change-number'),
                  onPressed: _busy ? null : () => setState(() => _otpSent = false),
                  child: Text(l.changeNumber),
                ),
                TextButton(
                  key: const Key('resend-otp'),
                  onPressed: _busy ? null : () => _run(() => api.changeMobile(_mobile.text.trim())),
                  child: Text(l.resendOtp),
                ),
              ]),
            if (_otpSent) ...[
              const SizedBox(height: 16),
              Text(l.otpSentTo(_mobile.text)),
              const SizedBox(height: 8),
              OtpInput(
                key: const Key('otp'),
                onCompleted: (code) => _run(() async {
                  final me = await api.verifyMobile(_mobile.text.trim(), code);
                  ref.read(sessionProvider.notifier).updateMe(me);
                  refreshProfile(ref);
                  if (context.mounted) {
                    _toast(context, l.mobileChanged);
                    context.pop();
                  }
                }),
              ),
            ],
            if (_error != null && _error!.fields.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_err(context, _error!), style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            const SizedBox(height: 24),
            if (!_otpSent)
              PrimaryButton(
                label: l.sendOtp,
                loading: _busy,
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  _run(() async {
                    await api.changeMobile(_mobile.text.trim());
                    setState(() => _otpSent = true);
                  });
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// S-07 profile pop-up (from the avatar on home screens).
Future<void> showProfileSheet(BuildContext context, WidgetRef ref) {
  final outer = context; // the sheet's own context and ref are gone once it closes
  final outerRef = ref;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        final l = AppLocalizations.of(context);
        final session = ref.watch(sessionProvider);
        if (session is! SignedIn) return const SizedBox.shrink();
        final me = session.me;
        final settings = ref.watch(publicSettingsProvider).value;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CompletionRing(percent: me.profileCompletion, size: 56),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(me.name, style: Theme.of(context).textTheme.titleMedium),
                          Text(roleLabel(l, me.role)),
                        ],
                      ),
                    ),
                    verificationChip(context, me.verificationStatus),
                  ],
                ),
                const SizedBox(height: 16),
                if (me.walletBalanceInr != null && me.role != Role.receiver)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.walletBalance),
                    subtitle: MoneyText(me.walletBalanceInr!),
                    trailing: settings == null ? null : const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push(Routes.wallet);
                    },
                  ),
                ListTile(
                  key: const Key('menu-support'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.support_agent),
                  title: Text(l.support),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(Routes.support);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l.privacyPolicy),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(Routes.legal('privacy'));
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.gavel_outlined),
                  title: Text(l.termsOfUse),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(Routes.legal('terms'));
                  },
                ),
                ListTile(
                  key: const Key('menu-delete'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.person_remove_outlined, color: Theme.of(context).colorScheme.error),
                  title: Text(l.deleteAccount),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    requestAccountDeletion(outer, outerRef);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.trustScore),
                  trailing: TrustScoreBadge(score: me.trustScore),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(Routes.trustScore);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_outline),
                  title: Text(l.navProfile),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(Routes.profile);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.logout),
                  title: Text(l.actionSignOut),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final session = outerRef.read(sessionProvider.notifier);
                    final ok = await showConfirmSheet(outer, title: l.signOutTitle, message: l.signOutBody, confirmLabel: l.actionSignOut);
                    if (ok) await session.signOut();
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// A-206: shown when an action needs a VERIFIED account (the server still enforces NOT_VERIFIED).
Future<void> showCompleteVerificationSheet(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.completeVerificationTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(l.completeVerificationBody),
            const SizedBox(height: 24),
            PrimaryButton(
              label: l.goToProfile,
              onPressed: () {
                Navigator.pop(c);
                context.push(Routes.verification);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

/// Use before any action that needs VERIFIED; returns false (and shows the sheet) when not verified.
bool ensureVerified(BuildContext context, WidgetRef ref) {
  final session = ref.read(sessionProvider);
  if (session is SignedIn && session.me.verificationStatus == VerificationStatus.verified) return true;
  showCompleteVerificationSheet(context);
  return false;
}

/// "Fields marked * are required" above a form (item 6: make mandatory fields obvious).
class _RequiredLegend extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(AppLocalizations.of(context).requiredLegend, style: Theme.of(context).textTheme.bodySmall),
      );
}
