import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  const AppTypography._();

  // Spec: Plus Jakarta Sans (headings) and Inter (body).
  static String? get headingFont => _safeFont(() => GoogleFonts.plusJakartaSans().fontFamily);
  static String? get bodyFont => _safeFont(() => GoogleFonts.inter().fontFamily);

  static String? _safeFont(String? Function() fn) {
    try {
      return fn();
    } catch (_) {
      return null;
    }
  }

  static TextTheme _safeHeadingTheme() {
    try {
      return GoogleFonts.plusJakartaSansTextTheme();
    } catch (_) {
      return ThemeData.light().textTheme;
    }
  }

  static TextTheme _safeBodyTheme() {
    try {
      return GoogleFonts.interTextTheme();
    } catch (_) {
      return ThemeData.light().textTheme;
    }
  }

  static TextTheme textTheme() {
    final heading = _safeHeadingTheme();
    final body = _safeBodyTheme();

    TextStyle h(TextStyle? base, {required double size, required FontWeight weight, required double height, Color? color}) {
      return (base ?? const TextStyle()).copyWith(
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color ?? AppColors.onSurface,
      );
    }

    TextStyle b(TextStyle? base, {required double size, required FontWeight weight, required double height, Color? color}) {
      return (base ?? const TextStyle()).copyWith(
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color ?? AppColors.onSurfaceVariant,
      );
    }

    return TextTheme(
      headlineLarge: h(heading.headlineLarge, size: 32, weight: FontWeight.w700, height: 1.2, color: AppColors.onSurface),
      headlineMedium: h(heading.headlineMedium, size: 28, weight: FontWeight.w600, height: 1.25, color: AppColors.onSurface),
      headlineSmall: h(heading.headlineSmall, size: 22, weight: FontWeight.w600, height: 1.3, color: AppColors.onSurface),
      titleLarge: h(heading.titleLarge, size: 20, weight: FontWeight.w600, height: 1.3, color: AppColors.onSurface),
      titleMedium: h(heading.titleMedium, size: 16, weight: FontWeight.w600, height: 1.35, color: AppColors.onSurface),
      titleSmall: b(body.titleSmall, size: 14, weight: FontWeight.w600, height: 1.4, color: AppColors.onSurface),
      bodyLarge: b(body.bodyLarge, size: 16, weight: FontWeight.w400, height: 1.5, color: AppColors.onSurface),
      bodyMedium: b(body.bodyMedium, size: 16, weight: FontWeight.w400, height: 1.5, color: AppColors.onSurfaceVariant),
      bodySmall: b(body.bodySmall, size: 14, weight: FontWeight.w400, height: 1.5, color: AppColors.onSurfaceVariant),
      labelLarge: b(body.labelLarge, size: 14, weight: FontWeight.w600, height: 1.3, color: AppColors.onSurface),
      labelMedium: b(body.labelMedium, size: 12, weight: FontWeight.w500, height: 1.3, color: AppColors.onSurfaceVariant),
      labelSmall: b(body.labelSmall, size: 12, weight: FontWeight.w500, height: 1.3, color: AppColors.onSurfaceVariant),
    );
  }
}
