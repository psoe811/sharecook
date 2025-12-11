import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'device_type.dart';

class DeviceService {
  // --- Breakpoints ---
  static const double mobileMaxWidth = 460;
  static const double tabletMaxWidth = 1024;

  static DeviceType getDeviceTypeFromWidth(double width) {
    if (width <= mobileMaxWidth) return DeviceType.mobile;
    if (width <= tabletMaxWidth) return DeviceType.tablet;
    return DeviceType.desktop;
  }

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
