import 'package:flutter/material.dart';

// AppColors is a ThemeExtension so dynamic colors respond to light/dark switching.
// Static brand colors (purple, blue, gradients) live as `static const` and never change.
class AppColors extends ThemeExtension<AppColors> {
  // ── Instance (theme-dependent) ─────────────────────────────────────────────
  final Color background;
  final Color surface;
  final Color card;
  final Color cardLight;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color divider;
  final Color success;
  final Color error;

  const AppColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.cardLight,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.divider,
    required this.success,
    required this.error,
  });

  // ── Brand / accent (same in both themes) ───────────────────────────────────
  static const primaryGreen   = Color(0xFF8B5CF6); // purple
  static const lightGreen     = Color(0xFFBB86FC);
  static const gold           = Color(0xFF60A5FA); // light blue
  static const lightGold      = Color(0xFF93C5FD);
  static const amber          = Color(0xFF38BDF8);
  static const gradientStart  = Color(0xFF8B5CF6);
  static const gradientEnd    = Color(0xFF38BDF8);
  static const List<Color> primaryGradient = [Color(0xFF8B5CF6), Color(0xFF38BDF8)];

  // ── Theme instances ────────────────────────────────────────────────────────
  static const dark = AppColors(
    background:    Color(0xFF0C0A1E),
    surface:       Color(0xFF141230),
    card:          Color(0xFF1E1B3C),
    cardLight:     Color(0xFF262350),
    textPrimary:   Color(0xFFFFFFFF),
    textSecondary: Color(0xFFB0B3D9),
    textHint:      Color(0xFF6B6A90),
    divider:       Color(0xFF282560),
    success:       Color(0xFF4ADE80),
    error:         Color(0xFFEF5350),
  );

  static const light = AppColors(
    background:    Color(0xFFF8F6FF),
    surface:       Color(0xFFEDE9FF),
    card:          Color(0xFFFFFFFF),
    cardLight:     Color(0xFFF3F0FF),
    textPrimary:   Color(0xFF1A1535),
    textSecondary: Color(0xFF4A4870),
    textHint:      Color(0xFF9B98C0),
    divider:       Color(0xFFE4E0FF),
    success:       Color(0xFF16A34A),
    error:         Color(0xFFDC2626),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  // ── ThemeExtension overrides ───────────────────────────────────────────────
  @override
  AppColors copyWith({
    Color? background, Color? surface, Color? card, Color? cardLight,
    Color? textPrimary, Color? textSecondary, Color? textHint,
    Color? divider, Color? success, Color? error,
  }) =>
      AppColors(
        background:    background    ?? this.background,
        surface:       surface       ?? this.surface,
        card:          card          ?? this.card,
        cardLight:     cardLight     ?? this.cardLight,
        textPrimary:   textPrimary   ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        textHint:      textHint      ?? this.textHint,
        divider:       divider       ?? this.divider,
        success:       success       ?? this.success,
        error:         error         ?? this.error,
      );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      background:    Color.lerp(background,    other.background,    t)!,
      surface:       Color.lerp(surface,       other.surface,       t)!,
      card:          Color.lerp(card,          other.card,          t)!,
      cardLight:     Color.lerp(cardLight,     other.cardLight,     t)!,
      textPrimary:   Color.lerp(textPrimary,   other.textPrimary,   t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textHint:      Color.lerp(textHint,      other.textHint,      t)!,
      divider:       Color.lerp(divider,       other.divider,       t)!,
      success:       Color.lerp(success,       other.success,       t)!,
      error:         Color.lerp(error,         other.error,         t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme  => _build(AppColors.dark,  Brightness.dark);
  static ThemeData get lightTheme => _build(AppColors.light, Brightness.light);

  static ThemeData _build(AppColors c, Brightness brightness) => ThemeData(
        useMaterial3: true,
        brightness: brightness,
        scaffoldBackgroundColor: c.background,
        extensions: [c],
        colorScheme: ColorScheme(
          brightness: brightness,
          primary:      AppColors.primaryGreen,
          onPrimary:    Colors.white,
          secondary:    AppColors.gold,
          onSecondary:  Colors.white,
          surface:      c.surface,
          onSurface:    c.textPrimary,
          error:        c.error,
          onError:      Colors.white,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: c.surface,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: c.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
          iconTheme: IconThemeData(color: c.textPrimary),
        ),
        cardTheme: CardThemeData(
          color: c.card,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: c.textPrimary,
            minimumSize: const Size(double.infinity, 52),
            side: BorderSide(color: c.divider),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        segmentedButtonTheme: SegmentedButtonThemeData(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((s) =>
                s.contains(WidgetState.selected) ? AppColors.primaryGreen : c.cardLight),
            foregroundColor: WidgetStateProperty.resolveWith((s) =>
                s.contains(WidgetState.selected) ? Colors.white : c.textSecondary),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: c.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: c.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: c.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primaryGreen),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: c.error),
          ),
          labelStyle: TextStyle(color: c.textSecondary),
          hintStyle: TextStyle(color: c.textHint),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        dividerTheme: DividerThemeData(color: c.divider, thickness: 1),
        textTheme: TextTheme(
          displayLarge:  TextStyle(color: c.textPrimary, fontWeight: FontWeight.bold),
          displayMedium: TextStyle(color: c.textPrimary, fontWeight: FontWeight.bold),
          headlineLarge: TextStyle(color: c.textPrimary, fontWeight: FontWeight.bold),
          headlineMedium:TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600),
          headlineSmall: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600),
          titleLarge:    TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600),
          titleMedium:   TextStyle(color: c.textPrimary),
          titleSmall:    TextStyle(color: c.textSecondary),
          bodyLarge:     TextStyle(color: c.textPrimary),
          bodyMedium:    TextStyle(color: c.textSecondary),
          bodySmall:     TextStyle(color: c.textHint),
          labelLarge:    TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600),
        ),
      );
}
