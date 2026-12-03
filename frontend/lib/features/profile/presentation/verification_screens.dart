import 'dart:async';

import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/files/file_picking.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/field_limits.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/models.dart';
import '../../shared_shell/tab_screens.dart' show roleLabel;
import '../application/profile_providers.dart';
import '../data/profile_api.dart';
import 'labels.dart';

void _toast(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

String _err(BuildContext context, Object e) => errorMessage(AppLocalizations.of(context), e);

String _wire(DocumentType t) => t.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]}').toUpperCase();

/// Parses `?type=` of the document route.
DocumentType? documentTypeFromWire(String? v) {
  if (v == null) return null;
  for (final t in DocumentType.values) {
    if (_wire(t) == v) return t;
  }
  return null;
}

/// Any one of these counts as ID proof (contract §4, ProfileCompletion.ID_PROOFS; Aadhaar stays hidden until Q-04).
const idProofTypes = [DocumentType.pan, DocumentType.voterId, DocumentType.drivingLicence];

/// Which documents a document page offers: one fixed type, the ID-proof choice, or optional extras.
enum DocKind { fixed, idProof, optional }

DocKind docKindFromWire(String? v) => switch (v) {
      'id' => DocKind.idProof,
      'optional' => DocKind.optional,
      _ => DocKind.fixed,
    };

/// Route to the document page for [type] (or the ID-proof choice / optional extras).
String documentRoute({DocumentType? type, DocKind kind = DocKind.fixed}) {
  final q = [
    if (type != null) 'type=${_wire(type)}',
    if (kind == DocKind.idProof) 'kind=id',
    if (kind == DocKind.optional) 'kind=optional',
  ];
  return q.isEmpty ? Routes.profileDocument : '${Routes.profileDocument}?${q.join('&')}';
}

List<DocumentType> optionalDocTypes(Role role) => [if (role != Role.driver && role != Role.receiver) DocumentType.gstCert];

// ---------------------------------------------------------------------------------------------------------------
// Verification steps
// ---------------------------------------------------------------------------------------------------------------

/// One required step on the verification page, built from `GET /me/verification` items.
class VerifyStep {
  const VerifyStep({
    required this.id,
    required this.title,
    required this.hint,
    required this.done,
    required this.route,
    this.docTypes = const [],
  });

  final String id;
  final String title;
  final String hint;
  final bool done;

  /// Page that fills (or edits) this step.
  final String route;

  /// Documents that belong to this step (shown under it).
  final List<DocumentType> docTypes;
}

List<VerifyStep> verifyStepsFor(AppLocalizations l, VerificationInfo v) {
  bool done(String key) => v.items.any((i) => i.key == key && i.done);
  final keys = v.items.map((i) => i.key).toSet();
  final steps = <VerifyStep>[];
  if (keys.contains('NAME') || keys.contains('ADDRESS')) {
    steps.add(VerifyStep(
      id: 'BASICS',
      title: l.stepBasicsTitle,
      hint: l.stepBasicsHint,
      done: (!keys.contains('NAME') || done('NAME')) && (!keys.contains('ADDRESS') || done('ADDRESS')),
      route: Routes.profileEdit,
    ));
  }
  for (final item in v.items) {
    switch (item.key) {
      case 'NAME' || 'ADDRESS':
        break;
      case 'PHOTO':
        steps.add(VerifyStep(
          id: item.key,
          title: l.photo,
          hint: l.stepPhotoHint,
          done: item.done,
          route: documentRoute(type: DocumentType.photo),
          docTypes: const [DocumentType.photo],
        ));
      case 'ID_PROOF':
        steps.add(VerifyStep(
          id: item.key,
          title: l.idProof,
          hint: l.stepIdHint,
          done: item.done,
          route: documentRoute(kind: DocKind.idProof),
          docTypes: idProofTypes,
        ));
      case 'ROLE_PROFILE':
        steps.add(VerifyStep(id: item.key, title: l.roleDetails, hint: l.stepRoleHint, done: item.done, route: Routes.profileRole));
      case 'DRIVING_LICENCE':
        steps.add(VerifyStep(
          id: item.key,
          title: l.docDrivingLicence,
          hint: l.stepLicenceHint,
          done: item.done,
          route: documentRoute(type: DocumentType.drivingLicence),
          docTypes: const [DocumentType.drivingLicence],
        ));
      default:
        final type = documentTypeFromWire(item.key);
        steps.add(VerifyStep(
          id: item.key,
          title: verificationItemLabel(l, item.key),
          hint: l.stepCertHint,
          done: item.done,
          route: type == null ? Routes.verification : documentRoute(type: type),
          docTypes: [?type],
        ));
    }
  }
  return steps;
}

bool _canSubmit(VerificationInfo v) =>
    v.status == VerificationStatus.notSubmitted || v.status == VerificationStatus.notVerified;

/// S-06 Verification: progress, one card per required step (always editable), optional documents and
/// "Review & submit" once every step is done.
class VerificationScreen extends ConsumerWidget {
  const VerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final info = ref.watch(verificationProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.verificationTitle)),
      body: AsyncView(
        value: info,
        onRetry: () => ref.invalidate(verificationProvider),
        data: (v) {
          final session = ref.watch(sessionProvider);
          final role = session is SignedIn ? session.me.role : Role.unknown;
          final steps = verifyStepsFor(l, v);
          final total = v.items.fold<int>(0, (s, i) => s + i.weight);
          final percent = total == 0 ? 0 : (v.items.where((i) => i.done).fold<int>(0, (s, i) => s + i.weight) * 100 ~/ total);
          final left = steps.where((s) => !s.done).length;
          final stepTypes = {for (final s in steps) ...s.docTypes};
          final otherDocs = v.documents.where((d) => !stepTypes.contains(d.type)).toList();
          final optionalTypes = optionalDocTypes(role);
          final message = switch (v.status) {
            VerificationStatus.underReview => l.underReviewInfo(v.estimatedReviewHours ?? 24),
            VerificationStatus.notVerified => l.notVerifiedInfo,
            VerificationStatus.verified => l.verifiedInfo,
            _ => l.notSubmittedInfo,
          };
          return AppRefreshIndicator(
            onRefresh: () async => ref.invalidate(verificationProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _ProgressCard(status: v.status, percent: percent, left: left, message: message),
                const SizedBox(height: 20),
                SectionTitle(l.verifyStepsTitle, trailing: Text(l.requiredLegend, style: Theme.of(context).textTheme.bodySmall)),
                for (var i = 0; i < steps.length; i++)
                  _StepCard(
                    number: i + 1,
                    step: steps[i],
                    documents: v.documents.where((d) => steps[i].docTypes.contains(d.type)).toList(),
                  ),
                if (optionalTypes.isNotEmpty || otherDocs.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SectionTitle(
                    l.optionalDocsTitle,
                    trailing: optionalTypes.isEmpty
                        ? null
                        : TextButton.icon(
                            key: const Key('add-optional-doc'),
                            onPressed: () => context.push(documentRoute(kind: DocKind.optional)),
                            icon: const Icon(Icons.add),
                            label: Text(l.addDocument),
                          ),
                  ),
                  Text(l.optionalDocsHint, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  for (final d in otherDocs) _DocumentTile(doc: d, onEdit: () => context.push(documentRoute(type: d.type))),
                ],
                const SizedBox(height: 24),
                if (_canSubmit(v)) ...[
                  PrimaryButton(
                    key: const Key('review-submit'),
                    label: l.reviewAndSubmit,
                    icon: Icons.fact_check_outlined,
                    onPressed: left == 0 ? () => context.push(Routes.verificationReview) : null,
                  ),
                  if (left > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(l.completeStepsToSubmit, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.status, required this.percent, required this.left, required this.message});

  final VerificationStatus status;
  final int percent;
  final int left;
  final String message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CompletionRing(percent: percent, size: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  verificationChip(context, status),
                  const SizedBox(height: 6),
                  Text(l.overallProgress(percent), style: text.titleMedium),
                  if (left > 0) Text(l.stepsLeft(left), style: text.bodySmall),
                  const SizedBox(height: 6),
                  Text(message, style: text.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.number, required this.step, required this.documents});

  final int number;
  final VerifyStep step;
  final List<Document> documents;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final success = context.successColor;
    return Card(
      key: Key('step-${step.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: step.done ? success.withValues(alpha: 0.5) : scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(step.route),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: step.done ? success : scheme.surfaceContainerHighest,
                    foregroundColor: step.done ? Colors.white : scheme.onSurfaceVariant,
                    child: step.done ? const Icon(Icons.check, size: 18) : Text('$number', style: text.labelLarge),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${step.title} *', style: text.titleMedium),
                        const SizedBox(height: 2),
                        Text(step.hint, style: text.bodySmall),
                        const SizedBox(height: 8),
                        Text(
                          step.done ? l.stepDone : l.stepNotDone,
                          key: Key('step-state-${step.id}'),
                          style: text.labelMedium?.copyWith(color: step.done ? success : scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: step.done ? 1 : 0,
                            minHeight: 6,
                            color: success,
                            backgroundColor: scheme.surfaceContainerHighest,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  step.done
                      ? OutlinedButton.icon(
                          key: Key('step-edit-${step.id}'),
                          onPressed: () => context.push(step.route),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: Text(l.actionEdit),
                        )
                      : FilledButton(
                          key: Key('step-start-${step.id}'),
                          onPressed: () => context.push(step.route),
                          child: Text(l.actionStart),
                        ),
                ],
              ),
              for (final d in documents) ...[
                const SizedBox(height: 10),
                _DocumentTile(doc: d, onEdit: () => context.push(documentRoute(type: d.type))),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A saved document: thumbnail, type, masked number, validity (MM/YYYY), review status.
class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.doc, required this.onEdit});

  final Document doc;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          DocThumb(url: doc.viewUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(docTypeLabel(l, doc.type), style: text.titleSmall),
                if (doc.numberMasked != null) Text(doc.numberMasked!, style: text.bodySmall),
                if (doc.expiresOn != null) Text(l.expiresOnDate(Fmt.validity(doc.expiresOn!)), style: text.bodySmall),
                if (doc.rejectReason != null)
                  Text(l.rejectedReason(doc.rejectReason!), style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
                const SizedBox(height: 4),
                documentChip(context, doc.status),
              ],
            ),
          ),
          if (doc.viewUrl != null)
            IconButton(tooltip: l.previewAction, onPressed: () => _openFile(doc.viewUrl!), icon: const Icon(Icons.visibility_outlined)),
          if (doc.status == DocumentStatus.rejected)
            TextButton(onPressed: onEdit, child: Text(l.uploadAgain))
          else
            IconButton(tooltip: l.actionEdit, onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
        ],
      ),
    );
  }
}

/// Small preview of a saved file (signed `viewUrl`); a file icon for PDFs or when the link has expired.
class DocThumb extends StatelessWidget {
  const DocThumb({super.key, required this.url, this.size = 52});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(8)),
      child: Icon(Icons.description_outlined, color: scheme.onPrimaryContainer),
    );
    if (url == null) return fallback;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).previewAction,
      child: InkWell(
        onTap: () => _openFile(url!),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            url!,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          ),
        ),
      ),
    );
  }
}

/// Opens a signed file link in the browser (new tab on the web). The link lasts five minutes.
Future<void> _openFile(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

// ---------------------------------------------------------------------------------------------------------------
// Review & submit
// ---------------------------------------------------------------------------------------------------------------

/// Everything the user entered, with a link back to each part, then "Submit for verification".
class VerificationReviewScreen extends ConsumerStatefulWidget {
  const VerificationReviewScreen({super.key});

  @override
  ConsumerState<VerificationReviewScreen> createState() => _VerificationReviewScreenState();
}

class _VerificationReviewScreenState extends ConsumerState<VerificationReviewScreen> {
  bool _confirmed = false;
  bool _busy = false;

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(profileApiProvider).submit();
      refreshProfile(ref);
      await ref.read(sessionProvider.notifier).refreshMe();
      if (mounted) {
        _toast(context, l.submittedForVerification);
        context.pop();
      }
    } catch (e) {
      if (mounted) _toast(context, _err(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final me = session is SignedIn ? session.me : null;
    final info = ref.watch(verificationProvider);
    final address = ref.watch(addressProvider);
    final roleProfile = ref.watch(roleProfileProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.verifyReviewTitle)),
      body: AsyncView(
        value: info,
        onRetry: () {
          ref.invalidate(verificationProvider);
          ref.invalidate(addressProvider);
          ref.invalidate(roleProfileProvider);
        },
        data: (v) {
          final a = address.value;
          final rp = roleProfile.value ?? const <String, dynamic>{};
          final canSubmit = _canSubmit(v) && verifyStepsFor(l, v).every((s) => s.done);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(l.reviewIntro, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 16),
              _ReviewSection(
                title: l.basicDetails,
                onEdit: () => context.push(Routes.profileEdit),
                rows: [
                  (l.nameLabel, me?.name),
                  (l.mobileLabel, me == null ? null : '+91 ${me.mobile}'),
                  if (me != null) (l.roleQuestion, roleLabel(l, me.role)),
                  (l.address, a == null ? null : [a.line, a.village, a.district, a.state, a.pin].where((s) => s.isNotEmpty).join(', ')),
                ],
              ),
              _ReviewSection(
                title: l.roleDetails,
                onEdit: () => context.push(Routes.profileRole),
                rows: me == null ? const [] : roleProfileRows(l, me.role, rp),
              ),
              _ReviewSection(
                title: l.documents,
                onEdit: () => context.pop(),
                children: [
                  for (final d in v.documents)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _DocumentTile(doc: d, onEdit: () => context.push(documentRoute(type: d.type))),
                    ),
                ],
              ),
              if (canSubmit) ...[
                CheckboxListTile(
                  key: const Key('confirm-details'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _confirmed,
                  onChanged: (x) => setState(() => _confirmed = x ?? false),
                  title: Text(l.confirmDetailsCorrect),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  key: const Key('submit-verification'),
                  label: l.submitForVerification,
                  loading: _busy,
                  onPressed: _confirmed ? _submit : null,
                ),
              ] else
                Text(l.completeStepsToSubmit, textAlign: TextAlign.center),
            ],
          );
        },
      ),
    );
  }
}

/// Label/value pairs of the role profile for the review page.
List<(String, String?)> roleProfileRows(AppLocalizations l, Role role, Map<String, dynamic> d) {
  String? s(String k) {
    final v = d[k];
    if (v == null) return null;
    if (v is List) return v.isEmpty ? null : v.join(', ');
    final t = '$v'.trim();
    return t.isEmpty ? null : t;
  }

  return switch (role) {
    Role.loadProvider => [
        (l.accountType, switch (s('accountType')) { 'BUSINESS' => l.business, 'INDIVIDUAL' => l.individual, final x => x }),
        (l.businessNameOptional, s('businessName')),
        (l.gstinOptional, s('gstin')),
      ],
    Role.farmerNetwork => [
        (l.networkName, s('networkName')),
        (l.registrationNumber, s('registrationNumber')),
        (l.idType, s('idType')),
        (l.idNumber, s('idNumber')),
        (l.contactPerson, s('contactPerson')),
        (l.state, s('state')),
        (l.district, s('district')),
      ],
    Role.driver => [
        (l.licenceNumber, s('licenceNumber')),
        (l.licenceValidUntil, s('licenceValidUntil') == null ? null : Fmt.validity(s('licenceValidUntil')!)),
        (l.vehicleClasses, s('vehicleClasses')),
        (l.emergencyContact, s('emergencyContact')),
      ],
    Role.organization => [
        (l.orgName, s('orgName')),
        (l.contactPerson, s('contactPerson')),
        (l.gstinOptional, s('gstin')),
        (l.panOptional, s('pan')),
      ],
    _ => [(l.businessNameOptional, s('businessName'))],
  };
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({required this.title, required this.onEdit, this.rows = const [], this.children = const []});

  final String title;
  final VoidCallback onEdit;
  final List<(String, String?)> rows;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(title, style: text.titleMedium)),
              TextButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 18), label: Text(l.actionEdit)),
            ]),
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 8, right: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: Text(label, style: text.bodySmall)),
                    Expanded(
                      flex: 3,
                      child: Text(
                        value ?? l.noValue,
                        style: value == null ? text.bodyMedium?.copyWith(color: Theme.of(context).hintColor) : text.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ...children,
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Document page
// ---------------------------------------------------------------------------------------------------------------

/// A-202/A-203: add or change a document. A saved document opens read-only with an Edit button; in edit mode the
/// saved file can be removed and new files added (Google-Forms style file list), then Save.
class DocumentFormScreen extends ConsumerStatefulWidget {
  const DocumentFormScreen({
    super.key,
    this.type,
    this.replaceId,
    this.kind = DocKind.fixed,
    this.truck = false,
    this.orgTruckId,
  });

  final DocumentType? type;
  final String? replaceId;
  final DocKind kind;

  /// Owner-driver truck documents (RC, insurance, permit) via `POST /driver/truck/documents`.
  final bool truck;

  /// Organization truck documents via `POST /org/trucks/{id}/documents` (OR-02).
  final String? orgTruckId;

  @override
  ConsumerState<DocumentFormScreen> createState() => _DocumentFormScreenState();
}

class _DocumentFormScreenState extends ConsumerState<DocumentFormScreen> {
  static const _maxBytes = 10 * 1024 * 1024;

  final _number = TextEditingController();
  DocumentType? _type;
  DateTime? _expires;
  final List<PickedUpload> _files = [];
  final _uploaded = <PickedUpload, String>{};
  double? _progress;
  AppException? _error;

  /// Null until the user taps Edit on a saved document.
  bool _editing = false;
  bool _savedFileRemoved = false;

  static const _needsNumber = {DocumentType.pan, DocumentType.voterId, DocumentType.drivingLicence, DocumentType.gstCert,
      DocumentType.rc, DocumentType.insurance, DocumentType.nationalPermit};
  static const _needsExpiry = {DocumentType.drivingLicence, DocumentType.rc, DocumentType.insurance, DocumentType.nationalPermit};

  bool get _isTruck => widget.truck || widget.orgTruckId != null;

  int get _maxFiles => _type == DocumentType.photo ? 1 : 3;

  @override
  void initState() {
    super.initState();
    _type = widget.type;
  }

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  List<DocumentType> _allowed(Role role) {
    if (_isTruck) return const [DocumentType.rc, DocumentType.insurance, DocumentType.nationalPermit];
    return switch (widget.kind) {
      DocKind.idProof => idProofTypes,
      DocKind.optional => optionalDocTypes(role),
      DocKind.fixed => [
          ...idProofTypes,
          if (role == Role.farmerNetwork) DocumentType.fnRegistrationCert,
          if (role == Role.organization) DocumentType.orgRegistrationCert,
          ...optionalDocTypes(role),
        ],
    };
  }

  /// The saved document this page edits (own documents only), if any.
  Document? _saved(VerificationInfo? v) {
    if (_isTruck || v == null) return null;
    if (widget.replaceId != null) return v.documents.where((d) => d.id == widget.replaceId).firstOrNull;
    if (_type != null) return v.documents.where((d) => d.type == _type).firstOrNull;
    if (widget.kind == DocKind.idProof) return v.documents.where((d) => idProofTypes.contains(d.type)).firstOrNull;
    return null;
  }

  Future<void> _addFile() async {
    final l = AppLocalizations.of(context);
    if (_files.length >= _maxFiles) {
      _toast(context, l.maxFilesReached(_maxFiles));
      return;
    }
    final source = await showModalBottomSheet<PickSource>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.photo_camera_outlined), title: Text(l.camera), onTap: () => Navigator.pop(c, PickSource.camera)),
            ListTile(leading: const Icon(Icons.photo_library_outlined), title: Text(l.gallery), onTap: () => Navigator.pop(c, PickSource.gallery)),
            if (_type != DocumentType.photo)
              ListTile(leading: const Icon(Icons.picture_as_pdf_outlined), title: Text(l.pdfFile), onTap: () => Navigator.pop(c, PickSource.pdf)),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final f = await const FilePicking().pick(source);
      if (f == null) return;
      if (f.bytes.length > _maxBytes) {
        if (mounted) _toast(context, l.fileRules);
        return;
      }
      setState(() => _files.add(f));
    } catch (_) {
      // Picker closed or permission denied — nothing to do.
    }
  }

  Future<void> _submit(Document? saved) async {
    final l = AppLocalizations.of(context);
    // Number and expiry are required for the types that show them; a PAN number must look like one (audit PR5).
    final number = _number.text.trim().toUpperCase();
    final needsNumber = _type != null && _needsNumber.contains(_type);
    final needsExpiry = _type != null && _needsExpiry.contains(_type);
    final fields = [
      if (_type == null) FieldError('type', l.fieldRequired),
      if (_files.isEmpty) FieldError('fileIds', saved != null ? l.replaceFilesHint : l.fieldRequired),
      if (needsNumber && number.isEmpty) FieldError('number', l.fieldRequired),
      if (needsNumber && _type == DocumentType.pan && number.isNotEmpty && !Validators.idNumber('PAN', number))
        FieldError('number', l.idNumberInvalid),
      if (needsExpiry && _expires == null) FieldError('expiresOn', l.fieldRequired),
    ];
    if (fields.isNotEmpty) {
      setState(() => _error = AppException(kind: AppErrorKind.server, code: ApiErrorCode.validationFailed, fields: fields));
      return;
    }
    setState(() {
      _progress = 0;
      _error = null;
    });
    try {
      final api = ref.read(profileApiProvider);
      final ids = <String>[];
      // Reuse ids from an earlier partial attempt instead of uploading again (audit PR10).
      final files = List.of(_files);
      for (var i = 0; i < files.length; i++) {
        ids.add(_uploaded[files[i]] ??= await uploadFile(api.dio, files[i],
            onProgress: (p) => setState(() => _progress = (i + p) / files.length)));
      }
      if (_isTruck) {
        await api.saveTruckDocument(replaceId: widget.replaceId, type: _type!, fileIds: ids, number: number,
            expiresOn: _expires, orgTruckId: widget.orgTruckId);
      } else {
        // A rejected document is replaced in place; anything else is saved by type (creates or replaces).
        final replaceId = saved != null && saved.status == DocumentStatus.rejected && saved.type == _type ? saved.id : null;
        await api.saveDocument(replaceId: replaceId, type: _type!, fileIds: ids, number: number, expiresOn: _expires);
      }
      refreshProfile(ref);
      unawaited(ref.read(sessionProvider.notifier).refreshMe());
      if (mounted) {
        _toast(context, l.saved);
        context.pop();
      }
    } on AppException catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  String _requirement(AppLocalizations l) => switch (_type) {
        DocumentType.photo => l.stepPhotoHint,
        DocumentType.drivingLicence => l.stepLicenceHint,
        DocumentType.fnRegistrationCert || DocumentType.orgRegistrationCert => l.stepCertHint,
        _ when widget.kind == DocKind.idProof => l.stepIdHint,
        _ when widget.kind == DocKind.optional => l.optionalDocsHint,
        _ => l.maxFilesReached(_maxFiles),
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final role = session is SignedIn ? session.me.role : Role.unknown;
    final saved = _saved(_isTruck ? null : ref.watch(verificationProvider).value);
    final viewing = saved != null && !_editing;
    final busy = _progress != null;
    final allowed = _allowed(role);
    final title = _type != null
        ? docTypeLabel(l, _type!)
        : widget.kind == DocKind.idProof
            ? l.idProof
            : l.addDocument;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _RequirementCard(text: _requirement(l), optional: widget.kind == DocKind.optional),
          const SizedBox(height: 16),
          if (saved != null) ...[
            SectionTitle(l.uploadedDocument),
            _DocumentTile(doc: saved, onEdit: () => setState(() => _editing = true)),
            if (viewing) ...[
              const SizedBox(height: 8),
              Text(l.editToChange, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 16),
              PrimaryButton(
                key: const Key('doc-edit'),
                label: l.actionEdit,
                icon: Icons.edit_outlined,
                onPressed: () => setState(() {
                  _editing = true;
                  _type ??= saved.type;
                }),
              ),
            ],
            const SizedBox(height: 16),
          ],
          if (!viewing) ...[
            if (widget.type == null && allowed.length > 1)
              DropdownButtonFormField<DocumentType>(
                key: const Key('doc-type'),
                initialValue: allowed.contains(_type) ? _type : null,
                decoration: InputDecoration(labelText: '${l.documentType} *', errorText: _error?.fieldError('type')),
                items: [for (final t in allowed) DropdownMenuItem(value: t, child: Text(docTypeLabel(l, t)))],
                // A new type starts clean: no stale number or expiry from the previous type (audit PR9).
                onChanged: (t) => setState(() {
                  _type = t;
                  _number.clear();
                  _expires = null;
                  if (_files.length > _maxFiles) _files.removeRange(_maxFiles, _files.length);
                }),
              )
            else if (widget.type == null && allowed.length == 1 && _type == null)
              Builder(builder: (_) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _type == null) setState(() => _type = allowed.single);
                });
                return const SizedBox.shrink();
              }),
            if (_type != null && _needsNumber.contains(_type)) ...[
              const SizedBox(height: 12),
              TextField(
                key: const Key('doc-number'),
                controller: _number,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: Inputs.text(FieldLimits.idNumber),
                decoration: InputDecoration(
                  counterText: '',
                  labelText: '${l.docNumber} *',
                  helperText: saved?.numberMasked,
                  errorText: _error?.fieldError('number'),
                ),
              ),
            ],
            if (_type != null && _needsExpiry.contains(_type)) ...[
              const SizedBox(height: 12),
              MonthYearField(
                label: '${l.expiresOn} *',
                value: _expires,
                errorText: _error?.fieldError('expiresOn'),
                onChanged: (d) => setState(() => _expires = d),
              ),
            ],
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: Text('${l.whatToUpload} *', style: Theme.of(context).textTheme.titleSmall)),
              Text(l.filesCount(_files.length, _maxFiles), style: Theme.of(context).textTheme.bodySmall),
            ]),
            const SizedBox(height: 8),
            if (saved != null && !_savedFileRemoved)
              _FileTile(
                key: const Key('saved-file'),
                name: l.savedFile,
                subtitle: docTypeLabel(l, saved.type),
                leading: DocThumb(url: saved.viewUrl, size: 44),
                onRemove: busy ? null : () => setState(() => _savedFileRemoved = true),
              ),
            for (var i = 0; i < _files.length; i++)
              _FileTile(
                key: Key('doc-file-$i'),
                name: _files[i].name,
                subtitle: _size(_files[i].bytes.length),
                leading: _PickedThumb(file: _files[i]),
                onRemove: busy ? null : () => setState(() => _files.removeAt(i)),
              ),
            _AddFileButton(
              enabled: !busy && _files.length < _maxFiles,
              label: l.addFile,
              rules: l.fileRules,
              onTap: _addFile,
            ),
            if (_error?.fieldError('fileIds') != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_error!.fieldError('fileIds')!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            if (busy) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(value: _progress),
              Text(l.uploading(((_progress ?? 0) * 100).round())),
            ],
            if (_error != null && _error!.fields.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_err(context, _error!), style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            const SizedBox(height: 24),
            PrimaryButton(key: const Key('doc-save'), label: l.save, loading: busy, onPressed: () => _submit(saved)),
            if (saved != null)
              TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() {
                          _editing = false;
                          _savedFileRemoved = false;
                          _files.clear();
                          _error = null;
                        }),
                child: Text(l.actionCancel),
              ),
          ],
        ],
      ),
    );
  }

  static String _size(int bytes) =>
      bytes >= 1024 * 1024 ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB' : '${(bytes / 1024).ceil()} KB';
}

class _RequirementCard extends StatelessWidget {
  const _RequirementCard({required this.text, required this.optional});

  final String text;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Container(
      key: const Key('doc-requirements'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: scheme.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(l.whatToUpload, style: t.titleSmall?.copyWith(color: scheme.onSecondaryContainer)),
                  const SizedBox(width: 8),
                  StatusChip(
                    label: optional ? l.optionalTag : l.requiredTag,
                    color: optional ? context.statusColors.neutral : context.statusColors.warning,
                  ),
                ]),
                const SizedBox(height: 4),
                Text(text, style: t.bodyMedium?.copyWith(color: scheme.onSecondaryContainer)),
                const SizedBox(height: 2),
                Text(l.fileRules, style: t.bodySmall?.copyWith(color: scheme.onSecondaryContainer)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One attached file, like a Google Forms upload: preview, name, size and a remove button.
class _FileTile extends StatelessWidget {
  const _FileTile({super.key, required this.name, required this.subtitle, required this.leading, required this.onRemove});

  final String name;
  final String subtitle;
  final Widget leading;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(tooltip: l.actionRemove, onPressed: onRemove, icon: const Icon(Icons.close)),
        ],
      ),
    );
  }
}

class _PickedThumb extends StatelessWidget {
  const _PickedThumb({required this.file});

  final PickedUpload file;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isPdf = file.name.toLowerCase().endsWith('.pdf');
    final icon = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(8)),
      child: Icon(isPdf ? Icons.picture_as_pdf : Icons.image_outlined, color: scheme.onErrorContainer),
    );
    if (isPdf) return icon;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.memory(
        Uint8List.fromList(file.bytes),
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => icon,
      ),
    );
  }
}

class _AddFileButton extends StatelessWidget {
  const _AddFileButton({required this.enabled, required this.label, required this.rules, required this.onTap});

  final bool enabled;
  final String label;
  final String rules;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = enabled ? scheme.primary : scheme.onSurface.withValues(alpha: 0.38);
    return InkWell(
      key: const Key('doc-add-file'),
      borderRadius: BorderRadius.circular(12),
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: scheme.primary.withValues(alpha: enabled ? 0.06 : 0.02),
          border: Border.all(color: color.withValues(alpha: 0.6)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(Icons.upload_file, color: color),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color)),
            Text(rules, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
