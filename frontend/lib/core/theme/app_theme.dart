import 'package:material_ui/material_ui.dart';

/// Design tokens (docs/ui-guidelines.md). Widgets read these through the theme, never as literals.
abstract final class TranixColors {
  static const seed = navy;
  static const navy = Color(0xFF172B4D);
  /// Pale navy for highlighted surfaces.
  static const lightBlue = Color(0xFFE9ECF3);
  static const page = Color(0xFFF8FAFC);
  static const surfaceAlt = Color(0xFFF1F5F9);
  static const border = Color(0xFFE2E8F0);
  static const textSecondary = Color(0xFF64748B);
  static const textMuted = Color(0xFF94A3B8);
  static const amber = Color(0xFFF2A900);

  // Header and bottom bar: navy with white content and a white highlight.
  static const bar = navy;
  static const onBar = Colors.white;
  static const onBarMuted = Color(0xFFB8C4DA);
  static const success = Color(0xFF15803D);
  static const warning = Color(0xFFB45309);
  static const error = Color(0xFFDC2626);
  static const info = navy;
  static const neutral = Color(0xFF475569);
}

/// 4 px spacing scale.
abstract final class Gap {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

/// Status colours (foreground + soft background) as a theme extension, one set per brightness.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.neutral,
    required this.successBg,
    required this.warningBg,
    required this.errorBg,
    required this.infoBg,
    required this.neutralBg,
  });

  static const light = StatusColors(
    success: TranixColors.success,
    warning: TranixColors.warning,
    error: TranixColors.error,
    info: TranixColors.info,
    neutral: TranixColors.neutral,
    successBg: Color(0xFFDCFCE7),
    warningBg: Color(0xFFFEF3C7),
    errorBg: Color(0xFFFEE2E2),
    infoBg: TranixColors.lightBlue,
    neutralBg: TranixColors.surfaceAlt,
  );

  static const dark = StatusColors(
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
    info: Color(0xFF38BDF8),
    neutral: Color(0xFFCBD5E1),
    successBg: Color(0xFF052E16),
    warningBg: Color(0xFF451A03),
    errorBg: Color(0xFF450A0A),
    infoBg: Color(0xFF082F49),
    neutralBg: Color(0xFF334155),
  );

  final Color success, warning, error, info, neutral;
  final Color successBg, warningBg, errorBg, infoBg, neutralBg;

  Color backgroundOf(Color color) {
    if (color == success) return successBg;
    if (color == warning) return warningBg;
    if (color == error) return errorBg;
    if (color == info) return infoBg;
    return neutralBg;
  }

  @override
  StatusColors copyWith() => this;

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) => other is StatusColors && t >= 0.5 ? other : this;
}

abstract final class AppTheme {
  /// Light is the app default. Body text ≥ 16 sp; buttons ≥ 48 dp tall (ui-guidelines).
  static ThemeData light() => _build(Brightness.light);

  /// Prepared for later; not offered in the app yet.
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final page = isDark ? const Color(0xFF0F172A) : TranixColors.page;
    final card = isDark ? const Color(0xFF1E293B) : Colors.white;
    final alt = isDark ? const Color(0xFF334155) : TranixColors.surfaceAlt;
    final border = isDark ? const Color(0xFF334155) : TranixColors.border;
    final text = isDark ? const Color(0xFFF1F5F9) : TranixColors.navy;
    final secondaryText = isDark ? const Color(0xFF94A3B8) : TranixColors.textSecondary;
    final status = isDark ? StatusColors.dark : StatusColors.light;
    final scheme = ColorScheme.fromSeed(seedColor: TranixColors.seed, brightness: brightness).copyWith(
      primary: isDark ? const Color(0xFF60A5FA) : TranixColors.seed,
      onPrimary: isDark ? const Color(0xFF0F172A) : Colors.white,
      primaryContainer: isDark ? const Color(0xFF1E3A8A) : TranixColors.lightBlue,
      onPrimaryContainer: isDark ? const Color(0xFFDBEAFE) : TranixColors.navy,
      secondary: TranixColors.amber,
      secondaryContainer: isDark ? const Color(0xFF334155) : TranixColors.lightBlue,
      onSecondaryContainer: text,
      tertiary: isDark ? const Color(0xFF60A5FA) : TranixColors.navy,
      tertiaryContainer: isDark ? const Color(0xFF334155) : TranixColors.lightBlue,
      onTertiaryContainer: text,
      surfaceContainerLowest: card,
      surfaceContainerLow: card,
      surfaceContainer: card,
      surfaceContainerHigh: card,
      error: status.error,
      errorContainer: status.errorBg,
      onErrorContainer: status.error,
      surface: card,
      onSurface: text,
      onSurfaceVariant: secondaryText,
      surfaceContainerHighest: alt,
      outline: TranixColors.textMuted,
      outlineVariant: border,
    );
    const radius = 14.0;
    const controlRadius = 12.0;
    final base = ThemeData(colorScheme: scheme, useMaterial3: true, scaffoldBackgroundColor: page);
    final t = base.textTheme;
    TextStyle? style(TextStyle? s, double size, FontWeight weight, [double height = 1.35]) =>
        s?.copyWith(fontSize: size, fontWeight: weight, height: height, color: text);
    OutlineInputBorder input(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: color, width: width),
        );
    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(controlRadius));
    const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w500);
    return base.copyWith(
      extensions: [status],
      textTheme: t.copyWith(
        headlineSmall: style(t.headlineSmall, 24, FontWeight.w600),
        titleLarge: style(t.titleLarge, 18, FontWeight.w600),
        titleMedium: style(t.titleMedium, 16, FontWeight.w500),
        titleSmall: style(t.titleSmall, 14, FontWeight.w600),
        bodyLarge: style(t.bodyLarge, 16, FontWeight.w400, 1.4),
        bodyMedium: style(t.bodyMedium, 16, FontWeight.w400, 1.4),
        bodySmall: style(t.bodySmall, 13, FontWeight.w400)?.copyWith(color: secondaryText),
        labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: TranixColors.bar,
        foregroundColor: TranixColors.onBar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: Colors.black45,
        centerTitle: false,
        titleTextStyle: style(t.titleLarge, 22, FontWeight.w600)?.copyWith(color: TranixColors.onBar),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: BorderSide(color: border)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 48), shape: buttonShape, textStyle: buttonText),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: buttonShape,
          side: BorderSide(color: scheme.primary),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 44), shape: buttonShape, textStyle: buttonText),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: TranixColors.textMuted),
        border: input(border),
        enabledBorder: input(border),
        disabledBorder: input(alt),
        focusedBorder: input(scheme.primary, 2),
        errorBorder: input(scheme.error),
        focusedErrorBorder: input(scheme.error, 2),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: border),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: TranixColors.bar,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        indicatorColor: TranixColors.onBar,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? TranixColors.navy : TranixColors.onBarMuted),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? TranixColors.onBar : TranixColors.onBarMuted,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        dividerColor: border,
      ),
      dividerTheme: DividerThemeData(color: border, space: 24),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

/// Page tabs under the header: a separate white strip, equal widths, labels shrink rather than get cut off.
class HeaderTabBar extends StatelessWidget implements PreferredSizeWidget {
  const HeaderTabBar({super.key, required this.tabs});

  final List<Widget> tabs;

  @override
  Size get preferredSize => TabBar(tabs: tabs).preferredSize;

  @override
  Widget build(BuildContext context) => Material(
        color: Theme.of(context).colorScheme.surface,
        child: TabBar(
          labelPadding: const EdgeInsets.symmetric(horizontal: Gap.sm),
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorWeight: 3,
          tabs: [for (final t in tabs) FittedBox(fit: BoxFit.scaleDown, child: t)],
        ),
      );
}

extension StatusColorsX on BuildContext {
  Color get successColor => statusColors.success;

  StatusColors get statusColors => Theme.of(this).extension<StatusColors>() ?? StatusColors.light;
}
