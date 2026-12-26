import 'package:flutter/painting.dart';

/// Every colour of the public sites and shared widgets. Neutral dark + blue.
class ChrononColors {
  ChrononColors._();

  // ── Dark navy surfaces ───────────────────────────────────────────────────
  static const Color abyss = Color(0xFF121317); // page canvas
  static const Color navySurface = Color(0xFF17181D); // headers, nav, inputs
  static const Color navyRaised = Color(0xFF22252C); // menus, snackbars, hover
  static const Color navyBorder = Color(0xFF2A2C33); // 1px dividers, borders
  static const Color cardBg = Color(0xFF1A1C21); // translucent card (75%)

  // ── Brand & interactive ──────────────────────────────────────────────────
  static const Color cobalt = Color(0xFF1D4ED8);
  static const Color cyanAccent = Color(0xFF2563EB); // primary CTA, links
  static const Color cyanBright = Color(0xFF60A5FA); // hover, focus, small text
  static const Color cyanSoft = Color(0x332563EB); // tinted fills
  static const Color cyanLine = Color(0x802563EB); // tinted borders
  static const Color glow = Color(0x00000000); // logo / CTA glow
  static const Color onAccent = Color(0xFFFFFFFF); // text on cyanAccent

  // ── Typography ───────────────────────────────────────────────────────────
  static const Color textMain = Color(0xFFF4F4F5);
  static const Color textMuted = Color(0xFFA1A1AA);
  static const Color textDim = Color(0xFF8B8B94);

  // ── Status ───────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color alert = Color(0xFFEF4444);
  static const Color successSoft = Color(0x2610B981);
  static const Color warningSoft = Color(0x26F59E0B);
  static const Color alertSoft = Color(0x26EF4444);

  // ── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    colors: [cyanAccent, cobalt],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Ambient light behind public pages and the login screen.
  static const RadialGradient ambientPrimary = RadialGradient(
    center: Alignment(-0.6, -0.6),
    radius: 1.2,
    colors: [abyss, abyss, abyss],
    stops: [0.0, 0.45, 1.0],
  );

  static const RadialGradient ambientSecondary = RadialGradient(
    center: Alignment(0.8, -0.2),
    radius: 1.0,
    colors: [Color(0x00000000), Color(0x00000000)],
  );
}
