import 'package:flutter/material.dart';

/// "Kağıt + bronz" arşiv paletinin tema uzantısı.
///
/// Widget'lar ham hex değerleri yerine `Theme.of(context).extension<AppColors>()`
/// üzerinden bu token'lara erişir; böylece ışık/koyu tema geçişleri tek yerden
/// yönetilir ve renkler kod tabanına dağılmaz.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color canvas;
  final Color groupedCanvas;
  final Color surface;
  final Color ink;
  final Color inkSecondary;
  final Color separator;
  final Color accent;
  final Color accentSoft;
  final Color destructive;

  const AppColors({
    required this.canvas,
    required this.groupedCanvas,
    required this.surface,
    required this.ink,
    required this.inkSecondary,
    required this.separator,
    required this.accent,
    required this.accentSoft,
    required this.destructive,
  });

  static const light = AppColors(
    canvas: Color(0xFFFAF9F7),
    groupedCanvas: Color(0xFFF2F0EC),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF1A1714),
    inkSecondary: Color(0xFF6E675E),
    separator: Color(0xFFE6E2DB),
    accent: Color(0xFF8F5F14),
    accentSoft: Color(0x1FA9741C),
    destructive: Color(0xFFC0392B),
  );

  static const dark = AppColors(
    canvas: Color(0xFF14120F),
    groupedCanvas: Color(0xFF0E0D0B),
    surface: Color(0xFF1E1B17),
    ink: Color(0xFFF5F2EC),
    inkSecondary: Color(0xFFA29A8D),
    separator: Color(0xFF33302A),
    accent: Color(0xFFD9A54A),
    accentSoft: Color(0x2ED9A54A),
    destructive: Color(0xFFFF6B5C),
  );

  @override
  AppColors copyWith({
    Color? canvas,
    Color? groupedCanvas,
    Color? surface,
    Color? ink,
    Color? inkSecondary,
    Color? separator,
    Color? accent,
    Color? accentSoft,
    Color? destructive,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      groupedCanvas: groupedCanvas ?? this.groupedCanvas,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      separator: separator ?? this.separator,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      destructive: destructive ?? this.destructive,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      groupedCanvas: Color.lerp(groupedCanvas, other.groupedCanvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      separator: Color.lerp(separator, other.separator, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
    );
  }
}

/// Kısayol: `context.appColors.accent` gibi kullanım için uzantı.
extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
