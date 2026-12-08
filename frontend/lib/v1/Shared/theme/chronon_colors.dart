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

  // ── Dark navy surfaces ───────────────────────────────────────────────────
  static const Color abyss = Color(0xFF010C22); // page canvas
  static const Color navySurface = Color(0xFF011C3B); // headers, nav, inputs
  static const Color navyRaised = Color(0xFF02284F); // menus, snackbars, hover
  static const Color navyBorder = Color(0xFF01305A); // 1px dividers, borders
  static const Color cardBg = Color(0xBF011C3B); // translucent card (75%)

  // ── Brand & interactive ──────────────────────────────────────────────────
  static const Color cobalt = Color(0xFF024F86);
  static const Color cyanAccent = Color(0xFF048AC1); // primary CTA, links
  static const Color cyanBright = Color(0xFF38B6E8); // hover, focus, small text
  static const Color cyanSoft = Color(0x33048AC1); // tinted fills
  static const Color cyanLine = Color(0x66048AC1); // tinted borders
  static const Color glow = Color(0x66048AC1); // logo / CTA glow
  static const Color onAccent = Color(0xFF010C22); // text on cyanAccent

  // ── Typography ───────────────────────────────────────────────────────────
  static const Color textMain = Color(0xFFF1F5F9);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textDim = Color(0xFF7C8CA3);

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
