import 'package:intl/intl.dart';

/// Display formats from docs/ui-guidelines.md (`₹1,250`, `12.5 t`, `18 km`, `20 Nov, 9:30 am`).
abstract final class Fmt {
  static final _money = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final _oneDecimal = NumberFormat('#,##0.#', 'en_IN');

  static String money(num amountInr) => _money.format(amountInr);

  static String tonnes(num t) => '${_oneDecimal.format(t)} t';

  static String km(num km) => '${_oneDecimal.format(km)} km';

  /// Local time, e.g. `20 Nov, 9:30 am`.
  static String dateTime(DateTime at) {
    final local = at.toLocal();
    return '${DateFormat('d MMM', 'en').format(local)}, ${DateFormat('h:mm', 'en').format(local)} '
        '${local.hour < 12 ? 'am' : 'pm'}';
  }

  /// For history records, where the year matters: `20 Nov 2026, 9:30 am`.
  static String dateTimeYear(DateTime at) {
    final local = at.toLocal();
    return '${dateOnly(local)}, ${DateFormat('h:mm', 'en').format(local)} ${local.hour < 12 ? 'am' : 'pm'}';
  }

  /// `dd MMM yyyy, h:mm a` (architecture.md).
  static String fullDateTime(DateTime at) => DateFormat('dd MMM yyyy, h:mm a', 'en').format(at.toLocal());

  /// `20 Nov 2026`.
  static String dateOnly(DateTime d) => DateFormat('d MMM yyyy', 'en').format(d);

  /// `07/2028` — document validity is shown as month and year only.
  static String monthYear(DateTime d) => DateFormat('MM/yyyy', 'en').format(d);

  /// A server date (`2028-07-31`) as `07/2028`; anything unparsable is shown as is.
  static String validity(String isoDate) {
    final d = DateTime.tryParse(isoDate);
    return d == null ? isoDate : monthYear(d);
  }
}
