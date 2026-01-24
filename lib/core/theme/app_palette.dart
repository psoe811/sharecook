import 'package:flutter/material.dart';

/// Central color palette for the entire application.
///
/// Contains all color definitions organized by category:
/// - Brand colors (primary orange palette)
/// - Accent colors
/// - System colors (success, error, warning, info)
/// - Neutral grayscale palette
/// - Special purpose colors
/// - Component-specific colors
/// - Utility methods for creating transparent variants
class AppPalette {
   // ===== BRAND COLORS =====
  static const Color primary = Color(0xFFFF642F); 
  static const Color primaryLight = Color(0xFFFF8B63);
  static const Color primaryNeutral = Color(0xFFFFAA8D); 
  static const Color primaryDark = Color(0xFFCC4A1B); 
  
  // ===== ACCENT COLORS =====
  static const Color accentOrange = Color(0xFFE86A33);
  static const Color heroBlue = Color(0xFFE3F1FF);
  static const Color dialogBlue = Color(0xFF2D5D8C);
  static const Color hoverBlueDark = Color(0xFF30587A);
  static const Color hoverBlueSoftDark = Color(0xFFBDD2E4);
  static const Color hoverBlueLight = Color(0xFFE3F2FD);
  static const Color hoverBlueOutline = Color(0xFF42A5F5);
  static const Color blueLightDark = Color(0xFFAECCE4);
  static const Color blueDark = Color(0xFF8AADC9);
  static const Color goldSand = Color(0xFFFFEAA9);
  static const Color neutralSand = Color(0xFFFFF3D0);
  static const Color white01 = Color(0xFFF8F3F3);
  static const Color greyLightFooter = Color(0xFFF6F6F6);
  
  // ===== SYSTEM COLORS =====
  static const Color success = Color(0xFF4CAF50); 
  static const Color error = Color(0xFFEB5757); 
  static const Color warning = Color(0xFFFF9800); 
  static const Color info = Color(0xFF2196F3); 
  
  // ===== NEUTRAL PALETTE (GRAYSCALE) =====
  // Black and white
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  
  // --- Dark grays (descending darkness) ---
  static const Color grey950 = Color(0xFF141414);
  static const Color grey900 = Color(0xFF1A1A1A); 
  static const Color grey870 = Color(0xFF232526); 
  static const Color grey850 = Color(0xFF242424);
  static const Color grey800 = Color(0xFF333333);
  static const Color grey720 = Color(0xFF414345);
  static const Color grey700 = Color(0xFF4D4D4D);
  static const Color grey600 = Color(0xFF666666);
  
  // --- Medium grays ---
  static const Color grey500 = Color(0xFF808080);
  static const Color grey570 = Color(0xFF878787);
  static const Color grey400 = Color(0xFF999999);
  static const Color grey300 = Color(0xFFB3B3B3);
  
  // --- Light grays ---
  static const Color grey200 = Color(0xFFCCCCCC);
  static const Color grey100 = Color(0xFFE6E6E6);
  static const Color grey50 = Color(0xFFF3F3F3);
  static const Color grey25 = Color(0xFFFAFAFA); 
  
  // ===== SPECIAL COLORS =====
  static const Color lightYellow = Color(0xFFFAEE7F); 
  static const Color lightPeach = Color(0xFFFED6C0); 
  static const Color lightBlue = Color(0xFFEFF8FF); 
  static const Color lightGray = Color(0xFFF9F7F7); 
  static const Color lightGray2 = Color(0xFFE0E0E0);

  // ===== OTHER COLORS =====
  static const Color blue200 = Color(0xFF3477DA);
  static const Color lightSand = Color(0xFFFFF9F2);
  

  // ===== COMPONENT COLORS =====
  static const Color chipBackground = Color(0xFFE5E7EB); 
  static const Color chipText = Color(0xFF374151); 
  static const Color headerDark = Color(0xFF1F2937); 
  static const Color subHeader = Color(0xFF6B7280); 
  
  // ===== TRANSPARENT VARIANTS =====
  static Color get blackOpacity5 => const Color(0xFF000000).withValues(alpha: 0.05);
  static Color get blackOpacity7 => const Color(0xFF000000).withValues(alpha: 0.07);
  static Color get blackOpacity50 => const Color(0xFF000000).withValues(alpha: 0.5); 
  static Color get whiteOpacity50 => const Color(0xFFFFFFFF).withValues(alpha: 0.5);
  static Color get whiteOpacity90 => const Color(0xFFFFFFFF).withValues(alpha: 0.9);
  static Color get lightGrayAlpha03 => const Color(0xFFF9F7F7).withValues(alpha: 0.3);
  
  // Gray with transparency 
  static Color get greyOpacity => const Color(0xFF6E6C6C);
  
  // ===== UTILITY METHODS =====
  
  /// Creates primary color with custom transparency.
  ///
  /// [alpha]: Opacity value from 0.0 (transparent) to 1.0 (opaque)
  static Color primaryWithAlpha(double alpha) => primary.withValues(alpha: alpha);
  
  /// Creates gray color with custom transparency.
  ///
  /// [shade]: Gray shade (25, 50, 100, 200, ..., 900)
  /// [alpha]: Opacity value from 0.0 to 1.0
  static Color greyWithAlpha(int shade, double alpha) {
    final Color baseColor;
    switch (shade) {
      case 25: baseColor = grey25; break;
      case 50: baseColor = grey50; break;
      case 100: baseColor = grey100; break;
      case 200: baseColor = grey200; break;
      case 300: baseColor = grey300; break;
      case 400: baseColor = grey400; break;
      case 500: baseColor = grey500; break;
      case 600: baseColor = grey600; break;
      case 700: baseColor = grey700; break;
      case 800: baseColor = grey800; break;
      case 900: baseColor = grey900; break;
      default: baseColor = grey500; break;
    }
    return baseColor.withValues(alpha: alpha);
  }
  
  // --- Common transparency variants ---
  static Color get primaryWithAlpha01 => primary.withValues(alpha: 0.1);
  static Color get primaryWithAlpha08 => primary.withValues(alpha: 0.08);
  static Color get primaryWithAlpha12 => primary.withValues(alpha: 0.12);
  static Color get primaryWithAlpha16 => primary.withValues(alpha: 0.16);
  
  // --- Special colors with transparency ---
  static Color get lightYellowAlpha03 => lightYellow.withValues(alpha: 0.3);
  static Color get lightYellowAlpha02 => lightYellow.withValues(alpha: 0.2);
  static Color get lightPeachAlpha03 => lightPeach.withValues(alpha: 0.3);
  static Color get grey100Alpha03 => grey100.withValues(alpha: 0.3);
}