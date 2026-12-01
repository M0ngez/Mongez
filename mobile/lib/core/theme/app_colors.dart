import 'package:flutter/material.dart';

/// Mongez brand palette — single source of truth, shared with the web
/// dashboard (`front/src/pages/Landing.css`) and the custom Django
/// admin theme. The shape:
///
///   • Primary    : Mongez blue   #3498db  (trust, calm)
///   • Accent     : Fresh green   #2ecc71  ("go" / completion / verified)
///   • Dark       : Deep navy     (titles, primary text, dark surfaces)
///   • Light      : Cloud         (chip / banner washes)
///   • Danger     : Alizarin      #e74c3c  (errors, cancels)
///
/// Premium redesign tokens (shadows, dark navy surfaces) sit alongside
/// the legacy aliases so older widgets compile without edits.
class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────────────────────────
  // Mongez blue — primary brand color. Matches --mongez-blue on the web.
  static const Color primary = Color(0xFF3498DB); // Mongez blue
  static const Color primarySoft = Color(0xFF5DADE2); // tinted blue
  static const Color primaryDark = Color(0xFF2980B9); // hover / pressed
  static const Color primaryContainer = Color(0xFFE8F1FB); // soft blue wash
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF1B4F72);

  // Fresh green — accent / "go" / verified / completion.
  static const Color accent = Color(0xFF2ECC71);
  static const Color accentSoft = Color(0xFFA3E4C2);
  static const Color accentDark = Color(0xFF27AE60);

  // Sunny yellow for stars, urgency, featured tags.
  static const Color highlight = Color(0xFFF39C12);

  // Brand gradient — blue → green so banners and sticky CTAs feel
  // welcoming + active.
  static const List<Color> brandGradient = [
    Color(0xFF3498DB),
    Color(0xFF2ECC71),
  ];

  // ── Surfaces (cool, blue-tinted whites) ────────────────────────────────
  static const Color background = Color(0xFFF3F6FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEDF2F8); // chips / fills
  static const Color surfaceMuted = Color(0xFFF7FAFD);
  static const Color surfaceTinted = Color(0xFFE8F8F0); // green tint

  // Dark mode — deep navy direction from the redesign reference.
  static const Color backgroundDark = Color(0xFF0D1520);
  static const Color surfaceDark = Color(0xFF152232);
  static const Color surfaceVariantDark = Color(0xFF1D2D40);

  // ── Text / outline ─────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF12263A);
  static const Color textSecondary = Color(0xFF5C6F82);
  static const Color textTertiary = Color(0xFF90A0B2);
  static const Color textDisabled = Color(0xFFBDC3C7);
  static const Color outline = Color(0xFFE3EAF3);
  static const Color outlineStrong = Color(0xFFD0DBE8);

  static const Color textPrimaryDark = Color(0xFFE9F0F8);
  static const Color textSecondaryDark = Color(0xFFA5B6C8);
  static const Color textTertiaryDark = Color(0xFF7D90A5);
  static const Color outlineDark = Color(0xFF2B3E55);

  // ── Status ─────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF27AE60); // accentDark sibling
  static const Color warning = Color(0xFFF39C12); // matches highlight
  static const Color danger = Color(0xFFE74C3C); // --mongez-danger
  static const Color info = Color(0xFF2980B9); // primaryDark sibling

  // ── Legacy aliases still referenced by some widgets ───────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color gray9 = textPrimary;
  static const Color gray2 = Color(0xFFD5DBDB);
}

/// Pre-baked gradients for buttons, banners, cards.
class AppGradients {
  AppGradients._();

  static const LinearGradient brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: AppColors.brandGradient,
  );
}

/// Soft elevation tokens for the premium card language.
class AppShadows {
  AppShadows._();

  static const Color _tintLight = Color(0x1212364A); // navy 7%
  static const Color _tintStrong = Color(0x1A12364A); // navy 10%
  static const Color _tintDark = Color(0x66000000);

  /// Default card shadow — subtle lift on light surfaces.
  static const List<BoxShadow> card = [
    BoxShadow(color: _tintLight, blurRadius: 18, offset: Offset(0, 6)),
  ];

  /// Slightly stronger lift for floating elements (sticky CTAs, FABs).
  static const List<BoxShadow> elevated = [
    BoxShadow(color: _tintStrong, blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// Dark-mode cards rely on surface contrast instead of shadows,
  /// but a faint shadow keeps floating sheets readable.
  static const List<BoxShadow> cardDark = [
    BoxShadow(color: _tintDark, blurRadius: 16, offset: Offset(0, 6)),
  ];

  /// Floating bottom-navigation elevation (light): brand-tinted lift +
  /// small contact shadow so the pill reads as detached from the page.
  static const List<BoxShadow> floatingBar = [
    BoxShadow(color: Color(0x14154E77), blurRadius: 26, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 3)),
  ];

  /// Floating bottom-navigation elevation (dark): restrained, no glow.
  static const List<BoxShadow> floatingBarDark = [
    BoxShadow(color: Color(0x66000000), blurRadius: 20, offset: Offset(0, 8)),
  ];
}
