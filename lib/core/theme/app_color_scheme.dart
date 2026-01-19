import 'package:flutter/material.dart';
import 'app_palette.dart';

class AppColorScheme {
  static ColorScheme get lightColorScheme => ColorScheme.light(
    primary: AppPalette.primary,
    onPrimary: AppPalette.white, 
    secondary: AppPalette.grey500, 
    onSecondary: AppPalette.grey800,
    surface: AppPalette.white, 
    onSurface: AppPalette.black, 
    error: AppPalette.primary,
    onError: AppPalette.grey400, 
    outline: AppPalette.grey300,
    outlineVariant: AppPalette.grey200,
    surfaceContainer: AppPalette.grey25,
    surfaceContainerHigh: AppPalette.grey25,
    surfaceContainerHighest: AppPalette.grey25,
    onSurfaceVariant: AppPalette.grey700,
    surfaceTint: Colors.transparent, 
    primaryContainer: AppPalette.primary,
    onPrimaryContainer: AppPalette.white, 
  );
  
  static ColorScheme get darkColorScheme => ColorScheme.dark(
    primary: AppPalette.primary,
    onPrimary: AppPalette.white,
    primaryContainer: AppPalette.primaryDark,
    onPrimaryContainer: AppPalette.white,
    secondary: AppPalette.grey500,
    onSecondary: AppPalette.grey900,
    surface: AppPalette.grey950,
    onSurface: AppPalette.grey50,
    surfaceContainer: AppPalette.grey870,
    surfaceContainerHigh: AppPalette.grey870,
    surfaceContainerHighest: AppPalette.grey850,
    onSurfaceVariant: AppPalette.grey25,
    error: AppPalette.primaryLight,
    onError: AppPalette.white,
    outline: AppPalette.grey600,
    outlineVariant: AppPalette.grey700,
  );
}