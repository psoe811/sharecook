import 'package:riverpod/riverpod.dart';
import 'package:flutter/widgets.dart';
import 'device_service.dart';
import 'device_type.dart';

/// A Riverpod [Notifier] that tracks and manages the current device type.
///
/// This provider detects the device type (mobile, tablet, desktop) and allows
/// responsive UI adjustments based on screen size. It automatically updates
/// when the screen size changes or can be manually triggered.
///
/// ## Usage
///
/// ```dart
/// // Watch for device type changes
/// final deviceType = ref.watch(deviceProvider);
///
/// // Use in UI for responsive design
/// if (deviceType == DeviceType.desktop) {
///   return DesktopLayout();
/// } else if (deviceType == DeviceType.tablet) {
///   return TabletLayout();
/// } else {
///   return MobileLayout();
/// }
/// ```
///

class DeviceNotifier extends Notifier<DeviceType> {
  /// Initializes the notifier with a default device type.
  @override
  DeviceType build() => DeviceType.mobile;

  /// Updates the device type based on the current [BuildContext].
  ///
  /// This method should be called from within widget build methods to ensure
  /// the device type is updated when the screen size changes (e.g., on rotation
  /// or window resize).
  ///
  /// Example:
  /// 
  /// ```dart
  /// @override
  /// Widget build(BuildContext context) {
  ///   ref.read(deviceProvider.notifier).updateFromContext(context);
  ///   // ... rest of build method
  /// }
  /// ```
  ///
  /// [context]: The BuildContext used to determine the current screen size.
  void updateFromContext(BuildContext context) {
    final newType = DeviceService.detectFromContext(context);

    if (newType != state) {
      state = newType;
    }
  }

  /// Updates the device type based on a specific screen width.
  ///
  /// This method is useful for programmatic updates or when you have the
  /// screen width available without a BuildContext.
  ///
  /// Example:
  /// ```dart
  /// void onScreenSizeChanged(double width) {
  ///   ref.read(deviceProvider.notifier).updateFromWidth(width);
  /// }
  /// ```
  ///
  /// [width]: The screen width in logical pixels.
  void updateFromWidth(double width) {
    final newType = DeviceService.getDeviceTypeFromWidth(width);

    if (newType != state) {
      state = newType;
    }
  }
}

/// A global provider for [DeviceNotifier] to access the current [DeviceType].
///
/// ## Usage
/// Use this provider in your widgets to reactively listen to device changes:
/// ```dart
/// final deviceType = ref.watch(deviceProvider);
/// ```
final deviceProvider = NotifierProvider<DeviceNotifier, DeviceType>(
  DeviceNotifier.new,
);