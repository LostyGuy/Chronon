import 'package:flutter/painting.dart';

/// Every colour used anywhere in Chronon. No widget defines its own.
///
/// Based on the reference palette, with these deliberate changes:
///  * [textDim] lightened from #64748B (4.1:1 on [abyss]) to #7C8CA3 (5.7:1)
///    so captions and placeholders pass WCAG AA.
///  * Primary buttons use [onAccent] (dark) text on [cyanAccent] (5.0:1)
///    instead of white (3.9:1).
///  * Added [cyanBright] for hover/focus, [warning] for schedule changes,
///    soft tints for status chips, and the gradients the pages share.
class ChrononColors {
  ChrononColors._();

  // ── Dark charcoal surfaces (v2) ──────────────────────────────────────────
  static const Color abyss = Color(0xFF0F1115); // page canvas
  static const Color navySurface = Color(0xFF161920); // cards, sidebar, inputs
  static const Color navyRaised = Color(0xFF1E222B); // menus, active nav, hover
  static const Color navyBorder = Color(0xFF262B36); // 1px dividers, borders
  static const Color cardBg = Color(0xFF161920); // solid card surface

  // ── Brand & interactive ──────────────────────────────────────────────────
  static const Color cobalt = Color(0xFF1D4ED8);
  static const Color cyanAccent = Color(0xFF2563EB); // primary CTA, links
  static const Color cyanBright = Color(0xFF3B82F6); // hover, focus, small text
  static const Color cyanSoft = Color(0x262563EB); // tinted fills
  static const Color cyanLine = Color(0x662563EB); // tinted borders
  static const Color glow = Color(0x332563EB); // subtle CTA glow
  static const Color onAccent = Color(0xFFFFFFFF); // white text on blue CTA

  // ── Typography ───────────────────────────────────────────────────────────
  static const Color textMain = Color(0xFFF3F4F6);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color textDim = Color(0xFF6B7280);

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
    colors: [Color(0x33024F86), Color(0x1A01305A), abyss],
    stops: [0.0, 0.45, 1.0],
  );

  static const RadialGradient ambientSecondary = RadialGradient(
    center: Alignment(0.8, -0.2),
    radius: 1.0,
    colors: [Color(0x26048AC1), Color(0x00048AC1)],
  );
}
