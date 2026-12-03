import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../utils/formatters.dart';

/// Document validity is printed as MM/YYYY, so only a month and year are asked for.
/// The value is the last day of that month (the server field stays a date).
Future<DateTime?> showMonthYearPicker(BuildContext context, {DateTime? initial, int yearsAhead = 30}) {
  final now = DateTime.now();
  final start = initial ?? DateTime(now.year + 1, now.month);
  return showDialog<DateTime>(
    context: context,
    builder: (c) => _MonthYearDialog(
      initial: start,
      firstYear: (initial != null && initial.year < now.year) ? initial.year : now.year,
      lastYear: now.year + yearsAhead,
    ),
  );
}

/// Last day of [year]/[month].
DateTime endOfMonth(int year, int month) => DateTime(year, month + 1, 0);

class _MonthYearDialog extends StatefulWidget {
  const _MonthYearDialog({required this.initial, required this.firstYear, required this.lastYear});

  final DateTime initial;
  final int firstYear;
  final int lastYear;

  @override
  State<_MonthYearDialog> createState() => _MonthYearDialogState();
}

class _MonthYearDialogState extends State<_MonthYearDialog> {
  late int _year = widget.initial.year.clamp(widget.firstYear, widget.lastYear);
  late int? _month = widget.initial.month;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l.pickMonthYear),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  key: const Key('year-prev'),
                  onPressed: _year > widget.firstYear ? () => setState(() => _year--) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('$_year', key: const Key('year-label'), style: Theme.of(context).textTheme.titleLarge),
                IconButton(
                  key: const Key('year-next'),
                  onPressed: _year < widget.lastYear ? () => setState(() => _year++) : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.6,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var m = 1; m <= 12; m++)
                  ChoiceChip(
                    key: Key('month-$m'),
                    showCheckmark: false,
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(DateFormat.MMM(locale).format(DateTime(2000, m)), textAlign: TextAlign.center),
                    ),
                    selected: _month == m,
                    selectedColor: scheme.primaryContainer,
                    onSelected: (_) => setState(() => _month = m),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.actionCancel)),
        FilledButton(
          key: const Key('month-year-ok'),
          onPressed: _month == null ? null : () => Navigator.pop(context, endOfMonth(_year, _month!)),
          child: Text(l.actionOk),
        ),
      ],
    );
  }
}

/// Tappable field that shows MM/YYYY and opens [showMonthYearPicker].
class MonthYearField extends StatelessWidget {
  const MonthYearField({super.key, required this.label, required this.value, required this.onChanged, this.errorText});

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        key: key == null ? const Key('month-year-field') : null,
        onTap: () async {
          final d = await showMonthYearPicker(context, initial: value);
          if (d != null) onChanged(d);
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            helperText: l.validityMonthHint,
            errorText: errorText,
            suffixIcon: const Icon(Icons.calendar_month),
          ),
          child: Text(value == null ? l.pickMonthYear : Fmt.monthYear(value!)),
        ),
      ),
    );
  }
}
