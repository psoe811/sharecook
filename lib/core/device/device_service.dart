import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'device_type.dart';

/// Service for detecting and determining the device type based on screen size.
///
/// Provides utility methods to identify whether the current device is a mobile,
/// tablet, or desktop based on screen width breakpoints.

class DeviceService {
  /// Breakpoints
  /// Maximum width (in logical pixels) threshold for mobile devices (460px).
  static const double mobileMaxWidth = 460;

  /// Maximum width (in logical pixels) threshold for tablets (1024px).
  static const double tabletMaxWidth = 1024;

  /// Determines the device type based on screen width.
  ///
  /// Uses predefined breakpoints:
  /// - Mobile: width ≤ 460
  /// - Tablet: width ≤ 1024 (and > 460)
  /// - Desktop: width > 1024
  ///
  /// Example:
  /// ```dart
  /// final deviceType = DeviceService.getDeviceTypeFromWidth(800);
  /// // Returns DeviceType.tablet
  /// ```
  ///
  /// [width]: Screen width in logical pixels.
  /// Returns: Corresponding [DeviceType].
  static DeviceType getDeviceTypeFromWidth(double width) {
    if (width <= mobileMaxWidth) return DeviceType.mobile;
    if (width <= tabletMaxWidth) return DeviceType.tablet;
    return DeviceType.desktop;
  }

  /// Detects device type from the current [BuildContext].
  ///
  /// On native platforms (iOS, Android), respects the actual device type.
  /// On desktop platforms (Windows, macOS, Linux), always returns [DeviceType.desktop].
  /// On web, uses screen width breakpoints.
  ///
  /// Example:
  /// ```dart
  /// @override
  /// Widget build(BuildContext context) {
  ///   final deviceType = DeviceService.detectFromContext(context);
  ///   return Text('Device: $deviceType');
  /// }
  /// ```
  ///
  /// [context]: BuildContext to access screen dimensions.
  /// Returns: Detected [DeviceType].
  static DeviceType detectFromContext(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    DeviceType type = getDeviceTypeFromWidth(width);

    if (!kIsWeb) {
      switch (defaultTargetPlatform) {
        case TargetPlatform.windows:
        case TargetPlatform.linux:
        case TargetPlatform.macOS:
          return DeviceType.desktop;
        default:
          return type;
      }
    }

    return type;
  }
}
