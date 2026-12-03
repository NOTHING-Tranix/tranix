import 'package:material_ui/material_ui.dart';

import '../../shared/models/enums.dart';
import '../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';

/// Status as coloured chip + text, never colour alone (ui-guidelines "Status chips").
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color, this.filled = false});

  factory StatusChip.load(BuildContext context, LoadStatus status) {
    final l = AppLocalizations.of(context);
    final c = context.statusColors;
    return switch (status) {
      LoadStatus.notAccepted => StatusChip(label: l.loadStatusNotAccepted, color: c.neutral),
      LoadStatus.accepted => StatusChip(label: l.loadStatusAccepted, color: c.info),
      LoadStatus.waitingForPickup => StatusChip(label: l.loadStatusWaitingForPickup, color: c.info),
      LoadStatus.amountNegotiation => StatusChip(label: l.loadStatusAmountNegotiation, color: c.warning),
      LoadStatus.locationReached => StatusChip(label: l.loadStatusLocationReached, color: c.info, filled: true),
      LoadStatus.pickedUp => StatusChip(label: l.loadStatusPickedUp, color: c.info, filled: true),
      LoadStatus.traveling => StatusChip(label: l.loadStatusTraveling, color: c.info, filled: true),
      LoadStatus.arrivedDestination =>
        StatusChip(label: l.loadStatusArrivedDestination, color: c.info, filled: true),
      LoadStatus.delivered => StatusChip(label: l.loadStatusDelivered, color: c.success),
      LoadStatus.cancelled => StatusChip(label: l.loadStatusCancelled, color: c.neutral),
      LoadStatus.unknown => StatusChip(label: l.statusUnknown, color: c.neutral),
    };
  }

  /// [forPayee]: the driver reads "payer says paid" as something still to confirm.
  factory StatusChip.payment(BuildContext context, PaymentStatus status, {bool forPayee = false}) {
    final l = AppLocalizations.of(context);
    final c = context.statusColors;
    return switch (status) {
      PaymentStatus.pending => StatusChip(label: l.paymentStatusPending, color: c.warning),
      PaymentStatus.paid => StatusChip(label: forPayee ? l.paymentPaidDriver : l.paymentStatusPaid, color: c.info),
      PaymentStatus.confirmed => StatusChip(label: l.paymentStatusConfirmed, color: c.success),
      PaymentStatus.disputed => StatusChip(label: l.paymentStatusDisputed, color: c.error),
      PaymentStatus.unknown => StatusChip(label: l.statusUnknown, color: c.neutral),
    };
  }

  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    // Capped width: long Tamil/Hindi labels at large text wrap instead of pushing tiles and rows out (A-1005).
    return Container(
      constraints: const BoxConstraints(maxWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? color : context.statusColors.backgroundOf(color),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: filled ? Theme.of(context).colorScheme.surface : color, fontSize: 13),
      ),
    );
  }
}
