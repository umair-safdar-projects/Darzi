import 'package:flutter/material.dart';

class AppColors {
  // ── Scaffold & Background Layers ─────────────────────────────────────────────
  // Slightly warm-gray for scaffold — gives cards depth to "float" on top
  static const Color background = Color(0xFFEFEAE0); // Refined warm parchment

  // Card & Sheet surfaces — pure white to float above background
  static const Color surface = Color(0xFFFFFFFF);

  // Soft mid-layer for section headers, chips, divider rows
  static const Color surfaceSoft = Color(0xFFF3EDE3); // Creamy sand

  // Slight elevation — for bottom sheets, dialogs
  static const Color surfaceVariant = Color(0xFFF8F5F0);

  // ── Borders & Dividers ───────────────────────────────────────────────────────
  static const Color border = Color(0xFFE0D8CC);       // Slightly richer than before
  static const Color borderLight = Color(0xFFEDE8DF);

  // ── Typography ───────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A242F);    // Deep Charcoal Blue
  static const Color textSecondary = Color(0xFF6B737C);  // Slightly darker for readability
  static const Color textMuted = Color(0xFF9BA3AC);      // Lightest text — labels, placeholders
  static const Color textOnDark = Color(0xFFFFFFFF);     // Text on primary/dark surfaces

  // ── Primary Brand Colors ─────────────────────────────────────────────────────
  static const Color primary = Color(0xFF1E2A38);        // Deep Slate/Navy Blue
  static const Color primaryLight = Color(0xFF2D3F52);   // Slightly lighter navy
  static const Color primaryDark = Color(0xFF0F1520);    // Very deep navy
  static const Color primarySurface = Color(0xFFE8EDF2); // Navy tint for chips/highlights

  // ── Gold Accent ──────────────────────────────────────────────────────────────
  static const Color accentGold = Color(0xFF9E8155);     // Matte Gold
  static const Color accentGoldLight = Color(0xFFC8AB7C);// Light Gold
  static const Color accentGoldSurface = Color(0xFFF5EDD8);// Gold tint background

  // ── Status Colors ────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF10B981);        // Emerald Green
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);        // Warm Amber
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFEF4444);         // Soft Red
  static const Color dangerLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);           // Blue for info
  static const Color infoLight = Color(0xFFDBEAFE);

  // ── Third-party Brand Colors ─────────────────────────────────────────────────
  static const Color whatsApp = Color(0xFF25D366);       // WhatsApp Green

  // ── Shadows ──────────────────────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 15,
      spreadRadius: 0,
      offset: const Offset(0, 5),
    ),
  ];

  // ── Deprecated Aliases (kept for compatibility) ──────────────────────────────
  static const Color textMain = textPrimary;
  static const Color textTertiary = textMuted;
  static const Color secondary = accentGold;
  static const Color accentBronze = primaryDark;
  static const Color statusCutting = warning;
  static const Color statusStitching = info;
  static const Color statusReady = success;
  static const Color statusOverdue = danger;
}
