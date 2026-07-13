import 'package:flutter/material.dart';

class AppColors {
  // ── Scaffold & Background Layers ─────────────────────────────────────────────
  static const Color background = Color(0xFFF4F6F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF8FAFC);
  static const Color surfaceVariant = Color(0xFFF1F5F9);

  // ── Borders & Dividers ───────────────────────────────────────────────────────
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);

  // ── Typography ───────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // ── Primary Brand — Extreme Cobalt ───────────────────────────────────────────
  static const Color primary = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF1E3A8A);
  static const Color primarySurface = Color(0xFFEFF6FF);

  // ── Vibrant Coral Accent ─────────────────────────────────────────────────────
  static const Color accentCoral = Color(0xFFFF4757);
  static const Color accentCoralLight = Color(0xFFFF6B81);
  static const Color accentCoralSurface = Color(0xFFFFF1F2);

  // ── Legacy gold (kept for compatibility) ─────────────────────────────────────
  static const Color accentGold = accentCoral;
  static const Color accentGoldLight = accentCoralLight;
  static const Color accentGoldSurface = accentCoralSurface;

  // ── Status Colors (Cobalt + Coral system) ────────────────────────────────────
  static const Color success = Color(0xFF059669);
  static const Color successLight = Color(0xFFECFDF5);
  static const Color warning = accentCoral;
  static const Color warningLight = accentCoralSurface;
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEF2F2);
  static const Color info = primary;
  static const Color infoLight = primarySurface;

  // ── Floating Nav ─────────────────────────────────────────────────────────────
  static const Color navBarBackground = Color(0xFF1E3A8A);
  static const Color navIconActive = Color(0xFFFFFFFF);
  static const Color navIconInactive = Color(0xFFCBD5E1);

  // ── Third-party ──────────────────────────────────────────────────────────────
  static const Color whatsApp = Color(0xFF25D366);

  // ── Bento Layout Tokens ──────────────────────────────────────────────────────
  static const double bentoRadius = 30.0;
  static const double bentoGap = 12.0;
  static const EdgeInsets bentoPadding = EdgeInsets.all(20);

  // ── Gradients ────────────────────────────────────────────────────────────────
  static const LinearGradient cobaltCoralGradient = LinearGradient(
    colors: [primary, accentCoral],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cobaltGradient = LinearGradient(
    colors: [primaryLight, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Shadows ──────────────────────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 20,
          spreadRadius: 0,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get bentoShadow => cardShadow;

  static List<BoxShadow> get navBarShadow => [
        BoxShadow(
          color: primaryDark.withValues(alpha: 0.35),
          blurRadius: 24,
          spreadRadius: 0,
          offset: const Offset(0, 10),
        ),
      ];

  // ── Deprecated Aliases ───────────────────────────────────────────────────────
  static const Color textMain = textPrimary;
  static const Color textTertiary = textMuted;
  static const Color secondary = accentCoral;
  static const Color accentBronze = primaryDark;
  static const Color statusCutting = primary;
  static const Color statusStitching = accentCoral;
  static const Color statusReady = primaryDark;
  static const Color statusOverdue = danger;
}
