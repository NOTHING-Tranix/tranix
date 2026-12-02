import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/models.dart';

String docTypeLabel(AppLocalizations l, DocumentType t) => switch (t) {
      DocumentType.pan => l.docPan,
      DocumentType.voterId => l.docVoterId,
      DocumentType.drivingLicence => l.docDrivingLicence,
      DocumentType.photo => l.docPhoto,
      DocumentType.fnRegistrationCert => l.docFnRegistrationCert,
      DocumentType.orgRegistrationCert => l.docOrgRegistrationCert,
      DocumentType.gstCert => l.docGstCert,
      DocumentType.aadhaarOffline => l.docAadhaar,
      DocumentType.rc => l.docRc,
      DocumentType.insurance => l.docInsurance,
      DocumentType.nationalPermit => l.docNationalPermit,
      DocumentType.unknown => l.statusUnknown,
    };

String verificationLabel(AppLocalizations l, VerificationStatus s) => switch (s) {
      VerificationStatus.notSubmitted => l.statusNotSubmitted,
      VerificationStatus.underReview => l.statusUnderReview,
      VerificationStatus.verified => l.statusVerified,
      VerificationStatus.notVerified => l.statusNotVerified,
      VerificationStatus.unknown => l.statusUnknown,
    };

/// Label for a `GET /me/verification` item key (server labels are English only).
String verificationItemLabel(AppLocalizations l, String key) => switch (key) {
      'NAME' => l.nameLabel,
      'PHOTO' => l.photo,
      'ADDRESS' => l.address,
      'ID_PROOF' => l.idProof,
      'ROLE_PROFILE' => l.roleDetails,
      'FN_REGISTRATION_CERT' => l.docFnRegistrationCert,
      'ORG_REGISTRATION_CERT' => l.docOrgRegistrationCert,
      'DRIVING_LICENCE' => l.docDrivingLicence,
      _ => key,
    };

Widget verificationChip(BuildContext context, VerificationStatus s) {
  final c = context.statusColors;
  final color = switch (s) {
    VerificationStatus.verified => c.success,
    VerificationStatus.underReview => c.info,
    VerificationStatus.notVerified => c.error,
    _ => c.neutral,
  };
  return StatusChip(label: verificationLabel(AppLocalizations.of(context), s), color: color);
}

Widget documentChip(BuildContext context, DocumentStatus s) {
  final l = AppLocalizations.of(context);
  final c = context.statusColors;
  return switch (s) {
    DocumentStatus.approved => StatusChip(label: l.docApproved, color: c.success),
    DocumentStatus.rejected => StatusChip(label: l.docRejected, color: c.error),
    DocumentStatus.pending => StatusChip(label: l.docPending, color: c.warning),
    DocumentStatus.unknown => StatusChip(label: l.statusUnknown, color: c.neutral),
  };
}

/// Same 30-day window the server uses for "expiring".
bool expiresWithin(Document d, int days) {
  final on = DateTime.tryParse(d.expiresOn ?? '');
  if (on == null) return false;
  final now = DateTime.now();
  return on.isBefore(DateTime(now.year, now.month, now.day + days));
}

/// Approved / Pending / Rejected from the server, plus Expiring soon / Expired from the validity date.
({String label, Color color, String meaning}) documentState(BuildContext context, Document d) {
  final l = AppLocalizations.of(context);
  final c = context.statusColors;
  if (d.status == DocumentStatus.rejected) return (label: l.docRejected, color: c.error, meaning: l.docMeaningRejected);
  if (expiresWithin(d, 0)) return (label: l.docsExpired, color: c.error, meaning: l.docMeaningExpired);
  if (d.status == DocumentStatus.pending) return (label: l.docPending, color: c.warning, meaning: l.docMeaningPending);
  if (d.status != DocumentStatus.approved) return (label: l.statusUnknown, color: c.neutral, meaning: '');
  if (expiresWithin(d, 30)) return (label: l.docsExpiring, color: c.warning, meaning: l.docMeaningExpiring);
  return (label: l.docApproved, color: c.success, meaning: l.docMeaningApproved);
}

/// One document as its own card: status, validity, meaning, preview and replace.
class DocumentCard extends StatelessWidget {
  const DocumentCard({super.key, required this.document, this.onReplace});

  final Document document;
  final VoidCallback? onReplace;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = document;
    final state = documentState(context, d);
    return AppCard(
      onTap: onReplace,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CardHeader(docTypeLabel(l, d.type), badge: StatusChip(label: state.label, color: state.color)),
        if (d.numberMasked != null) InfoRow(Icons.tag, d.numberMasked!),
        if (d.expiresOn != null) InfoRow(Icons.event_outlined, l.validUntil(Fmt.validity(d.expiresOn!))),
        if (state.meaning.isNotEmpty) InfoRow(Icons.info_outline, state.meaning),
        if (d.rejectReason != null) InfoRow(Icons.error_outline, d.rejectReason!),
        Wrap(spacing: Gap.sm, children: [
          if (d.viewUrl != null)
            TextButton.icon(
              onPressed: () => launchUrl(Uri.parse(d.viewUrl!), mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.visibility_outlined),
              label: Text(l.previewAction),
            ),
          if (onReplace != null)
            TextButton.icon(onPressed: onReplace, icon: const Icon(Icons.upload_file), label: Text(l.replaceAction)),
        ]),
      ]),
    );
  }
}
