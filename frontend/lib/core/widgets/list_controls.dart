import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Page padding that keeps content readable on tablets and desktop browsers.
EdgeInsets pagePadding(BuildContext context, {double bottom = Gap.lg}) {
  final side = math.max(Gap.lg, (MediaQuery.sizeOf(context).width - 760) / 2);
  return EdgeInsets.fromLTRB(side, Gap.lg, side, bottom);
}

/// Labelled search box with a clear button. Reports the query trimmed and lower-cased.
class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changed(String v) {
    setState(() {});
    widget.onChanged(v.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TextField(
      controller: _text,
      onChanged: _changed,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _text.text.isEmpty
            ? null
            : IconButton(
                tooltip: l.clearFilters,
                icon: const Icon(Icons.close),
                onPressed: () {
                  _text.clear();
                  _changed('');
                },
              ),
      ),
    );
  }
}

/// One-of-many filter shown as a scrolling row of chips, each with its record count.
class FilterTabs<T> extends StatelessWidget {
  const FilterTabs({super.key, required this.options, required this.selected, required this.onSelected});

  final List<(T, String, int)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Wraps onto a second line instead of scrolling a filter out of sight.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
      child: Wrap(
        spacing: Gap.sm,
        runSpacing: Gap.xs,
        children: [
          for (final (value, label, count) in options)
            ChoiceChip(
              label: Text('$label ($count)'),
              selected: value == selected,
              showCheckmark: false,
              selectedColor: scheme.primary,
              labelStyle: TextStyle(color: value == selected ? scheme.onPrimary : scheme.onSurface),
              onSelected: (_) => onSelected(value),
            ),
        ],
      ),
    );
  }
}

/// The shared card: 16 px padding, optionally tappable.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.all(Gap.lg), child: child)),
      );
}

/// Card title on the left, status badge on the right.
class CardHeader extends StatelessWidget {
  const CardHeader(this.title, {super.key, this.badge});

  final String title;
  final Widget? badge;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
          if (badge != null) ...[const SizedBox(width: Gap.sm), badge!],
        ],
      );
}

/// Icon + wrapping text line inside a card.
class InfoRow extends StatelessWidget {
  const InfoRow(this.icon, this.text, {super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: Gap.sm),
            Expanded(child: Text(text)),
          ],
        ),
      );
}

/// Important number with its label.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, required this.icon, this.onTap});

  final String label;
  final int value;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: Gap.sm),
              Text('$value', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Two tiles per row on phones, four on wider screens.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final columns = box.maxWidth >= 600 ? 4 : 2;
          final width = (box.maxWidth - Gap.sm * (columns - 1)) / columns;
          return Wrap(
            spacing: Gap.sm,
            children: [for (final c in children) SizedBox(width: width, child: c)],
          );
        },
      );
}

/// Outlined red style for destructive actions.
ButtonStyle destructiveStyle(BuildContext context) {
  final error = Theme.of(context).colorScheme.error;
  return OutlinedButton.styleFrom(foregroundColor: error, side: BorderSide(color: error));
}

/// Optional date range filter with a clear button.
class DateRangeButton extends StatelessWidget {
  const DateRangeButton({super.key, required this.value, required this.onChanged});

  final DateTimeRange? value;
  final ValueChanged<DateTimeRange?> onChanged;

  /// Whether [at] falls on a day inside [range] (every date when there is no range).
  static bool contains(DateTimeRange? range, DateTime at) {
    if (range == null) return true;
    final day = DateUtils.dateOnly(at.toLocal());
    return !day.isBefore(DateUtils.dateOnly(range.start)) && !day.isAfter(DateUtils.dateOnly(range.end));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = value;
    return Row(children: [
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime.now().add(const Duration(days: 90)),
              initialDateRange: r,
            );
            if (picked != null) onChanged(picked);
          },
          icon: const Icon(Icons.date_range),
          label: Text(r == null ? l.dateRange : '${Fmt.dateOnly(r.start)} – ${Fmt.dateOnly(r.end)}'),
        ),
      ),
      if (r != null) IconButton(tooltip: l.clearDates, icon: const Icon(Icons.close), onPressed: () => onChanged(null)),
    ]);
  }
}
