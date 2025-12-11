import 'package:riverpod/riverpod.dart';
import 'package:flutter/widgets.dart';
import 'device_service.dart';
import 'device_type.dart';

class DeviceNotifier extends Notifier<DeviceType> {
  @override
  DeviceType build() => DeviceType.mobile;

  void updateFromContext(BuildContext context) {
    final newType = DeviceService.detectFromContext(context);

    if (newType != state) {
      state = newType;
    }
  }

  void updateFromWidth(double width) {
    final newType = DeviceService.getDeviceTypeFromWidth(width);

    if (newType != state) {
      state = newType;
    }
  }
}

final deviceProvider = NotifierProvider<DeviceNotifier, DeviceType>(
  DeviceNotifier.new,
);