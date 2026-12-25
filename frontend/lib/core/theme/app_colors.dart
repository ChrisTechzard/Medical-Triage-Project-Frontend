import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Design tokens (UI/UX spec)
  static const Color primary = Color(0xFF006D77);
  static const Color secondary = Color(0xFF236863);
  static const Color surfaceDim = Color(0xFFF8FAFC);
  static const Color surfaceContainer = Color(0xFFF1F5F9);
  static const Color onSurface = Color(0xFF0F172A);
  static const Color onSurfaceVariant = Color(0xFF475569);
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);

  // Compatible aliases used across existing screens
  static const Color primaryDark = Color(0xFF005A63);
  static const Color primaryLight = Color(0xFFE6F3F4);
  static const Color primaryMid = Color(0xFFBFE0E3);

  static const Color background = surfaceDim;
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = surfaceContainer;
  static const Color border = Color(0xFFD7E3E5);
  static const Color borderLight = Color(0xFFE6ECEF);

  static const Color text = onSurface;
  static const Color textSecondary = onSurfaceVariant;
  static const Color textMuted = Color(0xFF64748B);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color successBg = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFFFBEB);
  static const Color danger = error;
  static const Color dangerBg = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF0EA5A4);
  static const Color infoBg = Color(0xFFF0FDFA);

  // Triage (kept for GP/clinical screens)
  static const Color triageEmergency = Color(0xFFDC2626);
  static const Color triageUrgent = Color(0xFFF97316);
  static const Color triageRoutine = success;
  static const Color triageSelfCare = Color(0xFF0EA5A4);
}
