import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Identitas visual Patungan: kertas krem hangat, tinta gelap, hijau
/// "uang beres", dan aksen kuning mentega.
abstract final class AppColors {
  static const green = Color(0xFF0B8A63);
  static const greenBright = Color(0xFF3DDC97);
  static const butter = Color(0xFFFFC94D);
  static const coral = Color(0xFFE5484D);
  static const coralSoft = Color(0xFFFF7A7E);

  static const paper = Color(0xFFF6F3EC);
  static const ink = Color(0xFF1A1C19);

  static const night = Color(0xFF0E1110);
  static const nightSurface = Color(0xFF161A18);
  static const nightHigh = Color(0xFF1F2421);
}

/// Warna tambahan yang tidak ada di [ColorScheme].
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.positive,
    required this.negative,
    required this.accent,
    required this.onAccent,
    required this.card,
    required this.muted,
    required this.hero,
    required this.onHero,
  });

  /// Saldo plus (akan menerima uang).
  final Color positive;

  /// Saldo minus (masih harus bayar).
  final Color negative;
  final Color accent;
  final Color onAccent;
  final Color card;
  final Color muted;

  /// Latar kartu ringkasan utama.
  final Color hero;
  final Color onHero;

  static const light = Palette(
    positive: Color(0xFF0B8A63),
    negative: Color(0xFFD93A3F),
    accent: AppColors.butter,
    onAccent: AppColors.ink,
    card: Colors.white,
    muted: Color(0xFF6E716B),
    hero: AppColors.ink,
    onHero: AppColors.paper,
  );

  static const dark = Palette(
    positive: AppColors.greenBright,
    negative: AppColors.coralSoft,
    accent: AppColors.butter,
    onAccent: AppColors.ink,
    card: AppColors.nightSurface,
    muted: Color(0xFF8F958F),
    hero: Color(0xFF1C3B2F),
    onHero: Color(0xFFEFF5F0),
  );

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      positive: l(positive, other.positive),
      negative: l(negative, other.negative),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      card: l(card, other.card),
      muted: l(muted, other.muted),
      hero: l(hero, other.hero),
      onHero: l(onHero, other.onHero),
    );
  }
}

extension ThemeContext on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}

abstract final class AppTheme {
  static const tabular = [FontFeature.tabularFigures()];

  static ThemeData light() => _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.green,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFD3F2E4),
      onPrimaryContainer: Color(0xFF053D2B),
      secondary: Color(0xFF8A6A00),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFFFEDC2),
      onSecondaryContainer: Color(0xFF3D2E00),
      tertiary: Color(0xFF5B5FC7),
      onTertiary: Colors.white,
      error: Color(0xFFD93A3F),
      onError: Colors.white,
      errorContainer: Color(0xFFFFE1E1),
      onErrorContainer: Color(0xFF6B0F12),
      surface: Colors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: Color(0xFF6E716B),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Color(0xFFFBFAF6),
      surfaceContainer: Color(0xFFF1EEE6),
      surfaceContainerHigh: Color(0xFFEBE7DD),
      surfaceContainerHighest: Color(0xFFE3DFD4),
      outline: Color(0xFFC9C5BA),
      outlineVariant: Color(0xFFE6E2D8),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: AppColors.ink,
      onInverseSurface: AppColors.paper,
      inversePrimary: AppColors.greenBright,
      surfaceTint: Colors.transparent,
    ),
    AppColors.paper,
    Palette.light,
  );

  static ThemeData dark() => _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.greenBright,
      onPrimary: Color(0xFF00281A),
      primaryContainer: Color(0xFF123B2C),
      onPrimaryContainer: Color(0xFFB7F5D9),
      secondary: AppColors.butter,
      onSecondary: AppColors.ink,
      secondaryContainer: Color(0xFF3A2F0E),
      onSecondaryContainer: Color(0xFFFFE7A8),
      tertiary: Color(0xFFA5A8FF),
      onTertiary: Color(0xFF1B1D5C),
      error: AppColors.coralSoft,
      onError: Color(0xFF3B0709),
      errorContainer: Color(0xFF451A1C),
      onErrorContainer: Color(0xFFFFD3D4),
      surface: AppColors.nightSurface,
      onSurface: Color(0xFFE9EDE9),
      onSurfaceVariant: Color(0xFF8F958F),
      surfaceContainerLowest: AppColors.night,
      surfaceContainerLow: Color(0xFF121614),
      surfaceContainer: AppColors.nightSurface,
      surfaceContainerHigh: AppColors.nightHigh,
      surfaceContainerHighest: Color(0xFF282E2A),
      outline: Color(0xFF3A423D),
      outlineVariant: Color(0xFF262C28),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFFE9EDE9),
      onInverseSurface: AppColors.night,
      inversePrimary: AppColors.green,
      surfaceTint: Colors.transparent,
    ),
    AppColors.night,
    Palette.dark,
  );

  static ThemeData _build(
    ColorScheme scheme,
    Color background,
    Palette palette,
  ) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Inter',
      brightness: scheme.brightness,
    );
    final t = base.textTheme;
    final textTheme = t
        .copyWith(
          displayMedium: t.displayMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -1.6,
            height: 1.05,
            fontFeatures: tabular,
          ),
          displaySmall: t.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
            height: 1.1,
            fontFeatures: tabular,
          ),
          headlineMedium: t.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
          headlineSmall: t.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
          titleLarge: t.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          titleSmall: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          labelLarge: t.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: tabular,
          ),
          labelMedium: t.labelMedium?.copyWith(fontFeatures: tabular),
          labelSmall: t.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
          bodyMedium: t.bodyMedium?.copyWith(fontFeatures: tabular),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final isDark = scheme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(20);

    return base.copyWith(
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? scheme.surfaceContainerHigh : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.titleSmall,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: textTheme.labelLarge,
        showCheckmark: false,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? AppColors.greenBright : AppColors.ink,
        foregroundColor: isDark ? AppColors.ink : AppColors.paper,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? scheme.surfaceContainer : background,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? scheme.surfaceContainer : background,
        surfaceTintColor: Colors.transparent,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.onSurface,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.onSurface,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: scheme.outlineVariant,
        labelStyle: textTheme.titleSmall,
        unselectedLabelStyle: textTheme.titleSmall,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.onSurface,
          selectedForegroundColor: background,
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: textTheme.labelLarge,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
