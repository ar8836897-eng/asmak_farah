import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const Color oceanDeep = Color(0xFF0D3750);
  static const Color oceanTeal = Color(0xFF11546E);
  static const Color oceanBright = Color(0xFF146E86);
  static const Color warmGold = Color(0xFFD4A24C);
  static const Color profitGreen = Color(0xFF15803D);
  static const Color expenseRed = Color(0xFFDC2626);
  static const Color warningAmber = Color(0xFFD97706);

  static const List<MapEntry<String, int>> accentOptions = [
    MapEntry('أزرق بحري', 0xFF11546E),
    MapEntry('كحلي ملكي', 0xFF0D3750),
    MapEntry('زمردي', 0xFF0F766E),
    MapEntry('أخضر داكن', 0xFF166534),
    MapEntry('نيلي', 0xFF3730A3),
    MapEntry('عنبري بحري', 0xFFB45309),
  ];

  static Color darken(Color color, [double amount = 0.2]) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  static Color lighten(Color color, [double amount = 0.14]) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  static Color ledgerColor({
    required double value,
    bool neutralOnZero = true,
  }) {
    if (neutralOnZero && value.abs() < 0.0001) {
      return oceanTeal;
    }
    return value >= 0 ? profitGreen : expenseRed;
  }

  static Color ledgerTextColor(
    BuildContext context, {
    required double value,
    bool neutralOnZero = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (neutralOnZero && value.abs() < 0.0001) {
      return Theme.of(context).colorScheme.onSurfaceVariant;
    }
    final base = value >= 0 ? profitGreen : expenseRed;
    return isDark ? lighten(base, 0.28) : darken(base, 0.06);
  }

  static Color ledgerSurfaceColor(
    BuildContext context, {
    required double value,
    double alpha = 0.12,
    bool neutralOnZero = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = ledgerColor(value: value, neutralOnZero: neutralOnZero);
    final adjusted = isDark ? lighten(base, 0.14) : base;
    return adjusted.withValues(alpha: alpha);
  }

  static Color ledgerBorderColor(
    BuildContext context, {
    required double value,
    double alpha = 0.35,
    bool neutralOnZero = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = ledgerColor(value: value, neutralOnZero: neutralOnZero);
    final adjusted = isDark ? lighten(base, 0.18) : base;
    return adjusted.withValues(alpha: alpha);
  }

  static BoxDecoration ledgerCardDecoration(
    BuildContext context, {
    required double value,
    double radius = 16,
    bool neutralOnZero = true,
  }) {
    return BoxDecoration(
      color: ledgerSurfaceColor(
        context,
        value: value,
        alpha: 0.10,
        neutralOnZero: neutralOnZero,
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: ledgerBorderColor(
          context,
          value: value,
          alpha: 0.35,
          neutralOnZero: neutralOnZero,
        ),
      ),
    );
  }

  static LinearGradient heroGradient(Color primary) => LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          lighten(primary, 0.08),
          primary,
          darken(primary, 0.12),
        ],
      );

  static ThemeData buildTheme({
    required bool darkMode,
    required int primaryColorValue,
  }) {
    final primary = Color(primaryColorValue);
    final brightness = darkMode ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      primary: darkMode ? lighten(primary, 0.22) : primary,
      secondary: warmGold,
    );
    final bg = darkMode ? const Color(0xFF0A141C) : const Color(0xFFF3F7FA);
    final card = darkMode ? const Color(0xFF12212E) : Colors.white;
    final border = darkMode ? const Color(0xFF213749) : const Color(0xFFDCE6EE);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Cairo',
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: card,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkMode ? const Color(0xFF0E1B26) : const Color(0xFFF7FAFC),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary.withValues(alpha: 0.45)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        labelStyle: TextStyle(
          fontFamily: 'Cairo',
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        elevation: 4,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1),
    );
  }
}
