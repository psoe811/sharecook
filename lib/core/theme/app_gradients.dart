import 'package:flutter/material.dart';
import 'app_palette.dart';

abstract class AppGradients {
  static LinearGradient get cardSharedLight => LinearGradient(
    begin: Alignment.topLeft,    
    end: Alignment.bottomRight, 
    colors: [
      AppPalette.greyWithAlpha(100, 0.5),
      AppPalette.whiteOpacity90,
    ],
  );

  static LinearGradient get cardSharedDark => LinearGradient(
    begin: Alignment.topLeft,    
    end: Alignment.bottomRight, 
    colors: [
      AppPalette.grey870,
      AppPalette.grey800,
    ],
  );

  static LinearGradient cardShared(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? cardSharedDark : cardSharedLight;
  }

  static LinearGradient get cardPlanerLight => LinearGradient(
    begin: Alignment.topLeft,    
    end: Alignment.bottomRight, 
    colors: [
      AppPalette.lightYellowAlpha02,
      AppPalette.whiteOpacity90,
    ],
  );

  static LinearGradient get cardSPlanerDark => LinearGradient(
    begin: Alignment.topLeft,    
    end: Alignment.bottomRight, 
    colors: [
      AppPalette.goldSand,
      AppPalette.neutralSand,
    ],
  );

  static LinearGradient cardPlaner(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? cardSPlanerDark : cardPlanerLight;
  }
}
