import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/settings_provider.dart';
import '../../../core/utils/field_limits.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/models.dart';
import '../../shared_shell/tab_screens.dart';
import '../application/auth_flow.dart';

/// Fixed +91 prefix, 10 digits, numeric keyboard (ui-guidelines "Forms").
class MobileField extends StatelessWidget {
  const MobileField({super.key, required this.controller, this.errorText, this.enabled = true});

  final TextEditingController controller;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TextFormField(
      key: const Key('mobile'),
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      autofillHints: const [AutofillHints.telephoneNumberNational],
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: l.mobileLabel, prefixText: '+91 ', counterText: '', errorText: errorText),
      validator: (v) => Validators.mobile(v) ? null : l.mobileInvalid,
    );
  }
}

/// S-03 page 1: mobile, name, role, consent → send SIGN_UP OTP.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, this.initialMobile});

  /// Pre-filled when the user came from sign-in with an unregistered number (D-38).
  final String? initialMobile;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  late final _mobile = TextEditingController(text: widget.initialMobile);
  final _name = TextEditingController();
  Role? _role;
  bool _consent = false;
  bool _submitted = false;
  bool _busy = false;
  AppException? _error;

  static const roles = [Role.loadProvider, Role.farmerNetwork, Role.organization, Role.driver, Role.receiver];

  @override
  void dispose() {
    _mobile.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final valid = _form.currentState!.validate();
    if (!valid || _role == null || !_consent) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authFlowProvider.notifier).start(
            AuthDraft(mode: AuthMode.signUp, mobile: _mobile.text.trim(), name: _name.text.trim(), role: _role),
          );
      if (mounted) unawaited(context.push(Routes.signUpOtp));
    } on AppException catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.actionSignUp), leading: BackButton(onPressed: () => context.go(Routes.welcome))),
      body: SafeArea(
        child: Form(
          key: _form,
          autovalidateMode: _submitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              MobileField(controller: _mobile, errorText: _error?.fieldError('mobile')),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('name'),
                controller: _name,
                textCapitalization: TextCapitalization.words,
                inputFormatters: Inputs.text(FieldLimits.name),
                decoration: InputDecoration(labelText: l.nameLabel, errorText: _error?.fieldError('name')),
                validator: (v) => Validators.name(v) ? null : l.nameInvalid,
              ),
              const SizedBox(height: 24),
              Text(l.roleQuestion, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in roles)
                    ChoiceChip(
                      key: Key('role-${r.name}'),
                      label: Text(roleLabel(l, r)),
                      selected: _role == r,
                      onSelected: (_) => setState(() => _role = r),
                    ),
                ],
              ),
              if (_submitted && _role == null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(l.roleRequired, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
              const SizedBox(height: 16),
              CheckboxListTile(
                key: const Key('consent'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _consent,
                onChanged: (v) => setState(() => _consent = v ?? false),
                title: Text(l.consentText),
                subtitle: _submitted && !_consent
                    ? Text(l.consentRequired, style: TextStyle(color: Theme.of(context).colorScheme.error))
                    : null,
              ),
              if (_error?.code == ApiErrorCode.mobileInUse)
                AccountHintCard(
                  message: l.errorMobileInUse,
                  hint: l.alreadyRegisteredHint,
                  actionLabel: l.actionSignIn,
                  onAction: () => context.go(Routes.signIn, extra: _mobile.text.trim()),
                )
              else if (_error != null && _error!.fields.isEmpty)
                _ErrorText(error: _error!),
              const SizedBox(height: 24),
              PrimaryButton(label: l.sendOtp, loading: _busy, onPressed: _submit),
              TextButton(onPressed: () => context.go(Routes.signIn), child: Text(l.signInInstead)),
            ],
          ),
        ),
      ),
    );
  }
}

/// S-04 page 1: mobile → send SIGN_IN OTP.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.initialMobile});

  final String? initialMobile;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  late final _mobile = TextEditingController(text: widget.initialMobile);
  bool _busy = false;
  AppException? _error;

  @override
  void dispose() {
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authFlowProvider.notifier).start(AuthDraft(mode: AuthMode.signIn, mobile: _mobile.text.trim()));
      if (mounted) unawaited(context.push(Routes.signInOtp));
    } on AppException catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.actionSignIn), leading: BackButton(onPressed: () => context.go(Routes.welcome))),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Field errors go under the field, as on sign-up (audit AU4).
              MobileField(controller: _mobile, errorText: _error?.fieldError('mobile')),
              // D-38: the account is checked before the OTP — an unknown number is asked to register first.
              if (_error?.code == ApiErrorCode.accountNotFound)
                AccountHintCard(
                  message: l.errorAccountNotFound,
                  hint: l.registerFirstHint,
                  actionLabel: l.registerNow,
                  onAction: () => context.go(Routes.signUp, extra: _mobile.text.trim()),
                )
              else if (_error != null && _error!.fieldError('mobile') == null)
                _ErrorText(error: _error!),
              const SizedBox(height: 24),
              PrimaryButton(label: l.sendOtp, loading: _busy, onPressed: _submit),
              TextButton(onPressed: () => context.go(Routes.signUp), child: Text(l.noAccount)),
            ],
          ),
        ),
      ),
    );
  }
}

/// S-03 / S-04 page 2: 6-digit OTP with resend timer from settings.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, this.signUp = false});

  /// Which form to return to when no OTP request is pending.
  final bool signUp;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  Timer? _timer;
  int _secondsLeft = 30;
  bool _busy = false;
  AppException? _error;
  String _code = '';

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    final settings = ref.read(publicSettingsProvider).value;
    _secondsLeft = settings?.otpResendSeconds ?? 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _secondsLeft = _secondsLeft > 0 ? _secondsLeft - 1 : 0);
      if (_secondsLeft == 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _verify() async {
    // Auto-verify on the 6th digit plus a Verify tap must not send the code twice (audit AU3).
    if (_busy || !Validators.otp(_code)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authFlowProvider.notifier).verify(_code);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _resending = false;

  Future<void> _resend() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _resending = true); // one resend at a time (audit AU2)
    try {
      await ref.read(authFlowProvider.notifier).resend();
      messenger.showSnackBar(SnackBar(content: Text(l.otpSent)));
      if (mounted) setState(_startTimer);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final draft = ref.watch(authFlowProvider);
    if (draft == null) {
      // No OTP was requested in this run (app restarted here, or the page was opened directly): go back to the
      // form instead of spinning forever (audit AU1).
      // Right after a successful verify the draft is also null; the session redirect handles that case.
      final back = widget.signUp ? Routes.signUp : Routes.signIn;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(sessionProvider) is! SignedIn) context.go(back);
      });
      return Scaffold(appBar: AppBar(), body: const LoadingView());
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.otpTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l.otpSentTo(draft.mobile), style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 24),
            OtpInput(
              key: const Key('otp'),
              onCompleted: (v) {
                _code = v;
                _verify();
              },
            ),
            if (_error != null) _ErrorText(error: _error!),
            if (_error?.code == ApiErrorCode.mobileInUse)
              TextButton(onPressed: () => context.go(Routes.signIn), child: Text(l.signInInstead)),
            const SizedBox(height: 24),
            PrimaryButton(label: l.verify, loading: _busy, onPressed: _verify),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _secondsLeft > 0 || _resending ? null : _resend,
              child: Text(_secondsLeft > 0 ? l.resendIn(_secondsLeft) : l.resendOtp),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText({required this.error});

  final AppException error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        errorMessage(AppLocalizations.of(context), error),
        key: const Key('auth-error'),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}

/// D-38: "no account / already registered" before any OTP, with a button to the other form.
class AccountHintCard extends StatelessWidget {
  const AccountHintCard({
    super.key,
    required this.message,
    required this.hint,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String hint;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      key: const Key('account-hint'),
      margin: const EdgeInsets.only(top: 16),
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.info_outline, color: scheme.onErrorContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(message, style: text.titleSmall?.copyWith(color: scheme.onErrorContainer)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(hint, style: text.bodyMedium?.copyWith(color: scheme.onErrorContainer)),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(key: const Key('account-hint-action'), onPressed: onAction, child: Text(actionLabel)),
            ),
          ],
        ),
      ),
    );
  }
}
