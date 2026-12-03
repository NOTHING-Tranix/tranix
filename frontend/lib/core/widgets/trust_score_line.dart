import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';

/// "Trust Score: 73/100" with an information button. The text lists only the events the server scores
/// (product spec §12).
class TrustScoreLine extends StatelessWidget {
  const TrustScoreLine({super.key, required this.score, this.label, this.onTap});

  final num score;

  /// Overrides the default "Trust Score: n/100" text (e.g. the shipper's score).
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.statusColors;
    final color = score >= 70 ? c.success : (score >= 50 ? c.warning : c.error);
    final text = label == null ? l.trustScoreOf(score.round()) : '$label: ${score.round()}/100';
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.verified_user, size: 18, color: color),
      const SizedBox(width: Gap.xs),
      Flexible(child: InkWell(onTap: onTap, child: Text(text))),
      IconButton(
        tooltip: l.trustScore,
        icon: const Icon(Icons.info_outline, size: 18),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(l.trustScore),
            content: SingleChildScrollView(child: Text(l.trustExplain)),
            actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(MaterialLocalizations.of(c).okButtonLabel))],
          ),
        ),
      ),
    ]);
  }
}
