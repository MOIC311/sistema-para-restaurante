import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_fonts.dart';
import 'app_sizer.dart';

/// Tipografía compartida: usa [txtStyle] o los estilos predefinidos por tamaño
/// y peso. Montserrat es la familia predeterminada; los estilos con sufijo `1`
/// usan Raleway.
class AppTextStyles {
  AppTextStyles._();

  /// Crea un estilo tipográfico escalable. Cambia `fontSize` para ajustar el
  /// tamaño, `fontWeight` para el grosor y `color` para el color.
  static TextStyle txtStyle(
    double fontSize,
    FontWeight fontWeight, {
    Color color = AppColors.ink,
    String fontFamily = AppFonts.montserrat,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: AppSizer.sp(fontSize),
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle _raleway(
    double fontSize,
    FontWeight fontWeight, {
    Color color = AppColors.ink,
  }) {
    return txtStyle(
      fontSize,
      fontWeight,
      color: color,
      fontFamily: AppFonts.raleway,
    );
  }

  static TextStyle _withPreset(TextStyle? base, TextStyle preset) =>
      (base ?? const TextStyle()).merge(preset);

  static final TextStyle txtStyle40w600 = txtStyle(
    40,
    FontWeight.w600,
    color: AppColors.white,
  );
  static final TextStyle txtStyle40w300 = txtStyle(
    40,
    FontWeight.w300,
    color: AppColors.white,
  );
  static final TextStyle txtStyle36w600 = txtStyle(
    36,
    FontWeight.w600,
    color: AppColors.orange,
  );
  static final TextStyle txtStyle32w700 = txtStyle(
    32,
    FontWeight.w700,
    color: AppColors.white,
  );
  static final TextStyle txtStyle32w600 = txtStyle(32, FontWeight.w600);
  static final TextStyle txtStyle32w601 = _raleway(32, FontWeight.w600);
  static final TextStyle txtStyle28w600 = txtStyle(28, FontWeight.w600);
  static final TextStyle txtStyle28w800 = txtStyle(28, FontWeight.w800);
  static final TextStyle txtStyle28w500 = txtStyle(28, FontWeight.w500);
  static final TextStyle txtStyle24w700 = txtStyle(24, FontWeight.w700);
  static final TextStyle txtStyle24w600 = txtStyle(24, FontWeight.w600);
  static final TextStyle txtStyle24w601 = _raleway(24, FontWeight.w600);
  static final TextStyle txtStyle24w500 = txtStyle(24, FontWeight.w500);
  static final TextStyle txtStyle21w700 = txtStyle(21, FontWeight.w700);
  static final TextStyle txtStyle21w701 = _raleway(21, FontWeight.w700);
  static final TextStyle txtStyle21w600 = txtStyle(21, FontWeight.w600);
  static final TextStyle txtStyle21w500 = txtStyle(21, FontWeight.w500);
  static final TextStyle txtStyle21w400 = txtStyle(21, FontWeight.w400);
  static final TextStyle txtStyle20w701 = _raleway(20, FontWeight.w700);
  static final TextStyle txtStyle20w700 = txtStyle(20, FontWeight.w700);
  static final TextStyle txtStyle20w600 = txtStyle(20, FontWeight.w600);
  static final TextStyle txtStyle20w601 = _raleway(20, FontWeight.w600);
  static final TextStyle txtStyle20w500 = txtStyle(20, FontWeight.w500);
  static final TextStyle txtStyle20w400 = txtStyle(20, FontWeight.w400);
  static final TextStyle txtStyle18w701 = _raleway(18, FontWeight.w700);
  static final TextStyle txtStyle18w600 = txtStyle(18, FontWeight.w600);
  static final TextStyle txtStyle18w601 = _raleway(18, FontWeight.w600);
  static final TextStyle txtStyle18w400 = txtStyle(18, FontWeight.w400);
  static final TextStyle txtStyle17w600 = txtStyle(17, FontWeight.w600);
  static final TextStyle txtStyle16w900 = txtStyle(16, FontWeight.w900);
  static final TextStyle txtStyle16w800 = txtStyle(16, FontWeight.w800);
  static final TextStyle txtStyle16w701 = _raleway(16, FontWeight.w700);
  static final TextStyle txtStyle16w700 = txtStyle(16, FontWeight.w700);
  static final TextStyle txtStyle16w600 = txtStyle(16, FontWeight.w600);
  static final TextStyle txtStyle16w601 = _raleway(16, FontWeight.w600);
  static final TextStyle txtStyle16w500 = txtStyle(16, FontWeight.w500);
  static final TextStyle txtStyle16w400 = txtStyle(16, FontWeight.w400);
  static final TextStyle txtStyle16w401 = _raleway(16, FontWeight.w400);
  static final TextStyle txtStyle15w700 = txtStyle(15, FontWeight.w700);
  static final TextStyle txtStyle15w600 = txtStyle(15, FontWeight.w600);
  static final TextStyle txtStyle15w500 = txtStyle(15, FontWeight.w500);
  static final TextStyle txtStyle15w400 = txtStyle(15, FontWeight.w400);
  static final TextStyle txtStyle15w401 = _raleway(15, FontWeight.w400);
  static final TextStyle txtStyle14_5w700 = txtStyle(14.5, FontWeight.w700);
  static final TextStyle txtStyle14_5w601 = _raleway(14.5, FontWeight.w600);
  static final TextStyle txtStyle14_5w600 = txtStyle(14.5, FontWeight.w600);
  static final TextStyle txtStyle14_5w500 = txtStyle(14.5, FontWeight.w500);
  static final TextStyle txtStyle14_5w400 = txtStyle(14.5, FontWeight.w400);
  static final TextStyle txtStyle14w700 = txtStyle(14, FontWeight.w700);
  static final TextStyle txtStyle14w600 = txtStyle(14, FontWeight.w600);
  static final TextStyle txtStyle14w500 = txtStyle(14, FontWeight.w500);
  static final TextStyle txtStyle14w601 = _raleway(14, FontWeight.w600);
  static final TextStyle txtStyle14w400 = txtStyle(14, FontWeight.w400);
  static final TextStyle txtStyle14w401 = _raleway(14, FontWeight.w400);
  static final TextStyle txtStyle13w700 = txtStyle(13, FontWeight.w700);
  static final TextStyle txtStyle13w601 = _raleway(13, FontWeight.w600);
  static final TextStyle txtStyle13w600 = txtStyle(13, FontWeight.w600);
  static final TextStyle txtStyle13w500 = txtStyle(13, FontWeight.w500);
  static final TextStyle txtStyle13w401 = _raleway(13, FontWeight.w400);
  static final TextStyle txtStyle13w400 = txtStyle(13, FontWeight.w400);
  static final TextStyle txtStyle13w300 = txtStyle(13, FontWeight.w300);
  static final TextStyle txtStyle12w500 = txtStyle(12, FontWeight.w500);
  static final TextStyle txtStyle12w400 = txtStyle(
    12,
    FontWeight.w400,
    color: AppColors.orange,
  );
  static final TextStyle txtStyle12w401 = _raleway(
    12,
    FontWeight.w400,
    color: AppColors.orange,
  );
  static final TextStyle txtStyle11w600 = txtStyle(11, FontWeight.w600);
  static final TextStyle txtStyle11w500 = txtStyle(11, FontWeight.w500);
  static final TextStyle txtStyle11w400 = txtStyle(
    11,
    FontWeight.w400,
    color: AppColors.ink.withValues(alpha: 0.6),
  );
  static final TextStyle txtStyle10w700 = txtStyle(
    10,
    FontWeight.w700,
    color: AppColors.orange,
  );
  static final TextStyle txtStyle10w500 = txtStyle(10, FontWeight.w500);
  static final TextStyle txtStyle10w400 = txtStyle(10, FontWeight.w400);
  static final TextStyle txtStyle6w600 = txtStyle(
    6,
    FontWeight.w600,
    color: AppColors.ink.withValues(alpha: 0.6),
  );

  /// Adapta los estilos Material a las familias y tamaños definidos aquí.
  static TextTheme apply(TextTheme base) {
    final ralewayBase = base.apply(fontFamily: AppFonts.raleway);
    return ralewayBase.copyWith(
      headlineMedium: _withPreset(
        ralewayBase.headlineMedium,
        txtStyle28w600,
      ).copyWith(color: AppColors.ink, fontWeight: FontWeight.bold),
      headlineSmall: _withPreset(ralewayBase.headlineSmall, txtStyle24w700),
      titleLarge: _withPreset(ralewayBase.titleLarge, txtStyle20w600),
      titleMedium: _withPreset(ralewayBase.titleMedium, txtStyle16w600),
      bodyLarge: _withPreset(
        ralewayBase.bodyLarge,
        _raleway(18, FontWeight.w400),
      ),
      bodyMedium: _withPreset(
        ralewayBase.bodyMedium,
        _raleway(16, FontWeight.w400),
      ),
      bodySmall: _withPreset(
        ralewayBase.bodySmall,
        _raleway(14, FontWeight.w400),
      ),
      labelLarge: _withPreset(
        ralewayBase.labelLarge,
        _raleway(16, FontWeight.w700),
      ),
    );
  }
}
