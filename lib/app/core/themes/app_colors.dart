import 'package:flutter/material.dart';

/// Palet Catppuccin lengkap untuk satu flavor.
/// Latte = light, Mocha = dark. https://catppuccin.com/palette
@immutable
class CatppuccinPalette {
  const CatppuccinPalette({
    required this.rosewater,
    required this.flamingo,
    required this.pink,
    required this.mauve,
    required this.red,
    required this.maroon,
    required this.peach,
    required this.yellow,
    required this.green,
    required this.teal,
    required this.sky,
    required this.sapphire,
    required this.blue,
    required this.lavender,
    required this.text,
    required this.subtext1,
    required this.subtext0,
    required this.overlay2,
    required this.overlay1,
    required this.overlay0,
    required this.surface2,
    required this.surface1,
    required this.surface0,
    required this.base,
    required this.mantle,
    required this.crust,
  });

  // Aksen
  final Color rosewater;
  final Color flamingo;
  final Color pink;
  final Color mauve;
  final Color red;
  final Color maroon;
  final Color peach;
  final Color yellow;
  final Color green;
  final Color teal;
  final Color sky;
  final Color sapphire;
  final Color blue;
  final Color lavender;

  // Teks
  final Color text;
  final Color subtext1;
  final Color subtext0;

  // Overlay & surface
  final Color overlay2;
  final Color overlay1;
  final Color overlay0;
  final Color surface2;
  final Color surface1;
  final Color surface0;

  // Latar
  final Color base;
  final Color mantle;
  final Color crust;

  static const latte = CatppuccinPalette(
    rosewater: Color(0xFFDC8A78),
    flamingo: Color(0xFFDD7878),
    pink: Color(0xFFEA76CB),
    mauve: Color(0xFF8839EF),
    red: Color(0xFFD20F39),
    maroon: Color(0xFFE64553),
    peach: Color(0xFFFE640B),
    yellow: Color(0xFFDF8E1D),
    green: Color(0xFF40A02B),
    teal: Color(0xFF179299),
    sky: Color(0xFF04A5E5),
    sapphire: Color(0xFF209FB5),
    blue: Color(0xFF1E66F5),
    lavender: Color(0xFF7287FD),
    text: Color(0xFF4C4F69),
    subtext1: Color(0xFF5C5F77),
    subtext0: Color(0xFF6C6F85),
    overlay2: Color(0xFF7C7F93),
    overlay1: Color(0xFF8C8FA1),
    overlay0: Color(0xFF9CA0B0),
    surface2: Color(0xFFACB0BE),
    surface1: Color(0xFFBCC0CC),
    surface0: Color(0xFFCCD0DA),
    base: Color(0xFFEFF1F5),
    mantle: Color(0xFFE6E9EF),
    crust: Color(0xFFDCE0E8),
  );

  static const mocha = CatppuccinPalette(
    rosewater: Color(0xFFF5E0DC),
    flamingo: Color(0xFFF2CDCD),
    pink: Color(0xFFF5C2E7),
    mauve: Color(0xFFCBA6F7),
    red: Color(0xFFF38BA8),
    maroon: Color(0xFFEBA0AC),
    peach: Color(0xFFFAB387),
    yellow: Color(0xFFF9E2AF),
    green: Color(0xFFA6E3A1),
    teal: Color(0xFF94E2D5),
    sky: Color(0xFF89DCEB),
    sapphire: Color(0xFF74C7EC),
    blue: Color(0xFF89B4FA),
    lavender: Color(0xFFB4BEFE),
    text: Color(0xFFCDD6F4),
    subtext1: Color(0xFFBAC2DE),
    subtext0: Color(0xFFA6ADC8),
    overlay2: Color(0xFF9399B2),
    overlay1: Color(0xFF7F849C),
    overlay0: Color(0xFF6C7086),
    surface2: Color(0xFF585B70),
    surface1: Color(0xFF45475A),
    surface0: Color(0xFF313244),
    base: Color(0xFF1E1E2E),
    mantle: Color(0xFF181825),
    crust: Color(0xFF11111B),
  );
}

/// Warna semantik khusus Arus (pemasukan, pengeluaran, nav, kartu saldo, dll).
/// Nilainya otomatis ikut tema aktif (light/dark).
///
/// Pakai: `context.appColors.income`
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.income,
    required this.expense,
    required this.transfer,
    required this.warning,
    required this.balanceGradient,
    required this.onGradient,
    required this.onGradientMuted,
    required this.navBackground,
    required this.navActive,
    required this.navInactive,
    required this.categoryPalette,
  });

  final Color income;
  final Color expense;
  final Color transfer;
  final Color warning;

  final LinearGradient balanceGradient;
  final Color onGradient; // teks/ikon di atas kartu gradien
  final Color onGradientMuted;

  final Color navBackground;
  final Color navActive;
  final Color navInactive;

  final List<Color> categoryPalette;

  factory AppColors.fromPalette(CatppuccinPalette p, {required bool dark}) {
    // Latte: gradien pekat, teks terang. Mocha: gradien pastel, teks gelap.
    final onGradient = dark ? p.crust : p.base;

    return AppColors(
      income: p.green,
      expense: p.red,
      transfer: p.teal,
      warning: p.yellow,
      balanceGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [p.blue, p.mauve],
      ),
      onGradient: onGradient,
      onGradientMuted: onGradient.withValues(alpha: 0.75),
      navBackground: p.surface0,
      navActive: p.blue,
      navInactive: p.overlay1,
      categoryPalette: [
        p.red,
        p.peach,
        p.yellow,
        p.green,
        p.teal,
        p.sky,
        p.blue,
        p.mauve,
        p.pink,
        p.flamingo,
      ],
    );
  }

  /// Positif hijau, negatif merah.
  Color forAmount(int amount) => amount < 0 ? expense : income;

  @override
  AppColors copyWith({
    Color? income,
    Color? expense,
    Color? transfer,
    Color? warning,
    LinearGradient? balanceGradient,
    Color? onGradient,
    Color? onGradientMuted,
    Color? navBackground,
    Color? navActive,
    Color? navInactive,
    List<Color>? categoryPalette,
  }) {
    return AppColors(
      income: income ?? this.income,
      expense: expense ?? this.expense,
      transfer: transfer ?? this.transfer,
      warning: warning ?? this.warning,
      balanceGradient: balanceGradient ?? this.balanceGradient,
      onGradient: onGradient ?? this.onGradient,
      onGradientMuted: onGradientMuted ?? this.onGradientMuted,
      navBackground: navBackground ?? this.navBackground,
      navActive: navActive ?? this.navActive,
      navInactive: navInactive ?? this.navInactive,
      categoryPalette: categoryPalette ?? this.categoryPalette,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      transfer: Color.lerp(transfer, other.transfer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      balanceGradient: LinearGradient.lerp(
        balanceGradient,
        other.balanceGradient,
        t,
      )!,
      onGradient: Color.lerp(onGradient, other.onGradient, t)!,
      onGradientMuted: Color.lerp(onGradientMuted, other.onGradientMuted, t)!,
      navBackground: Color.lerp(navBackground, other.navBackground, t)!,
      navActive: Color.lerp(navActive, other.navActive, t)!,
      navInactive: Color.lerp(navInactive, other.navInactive, t)!,
      categoryPalette: t < 0.5 ? categoryPalette : other.categoryPalette,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
