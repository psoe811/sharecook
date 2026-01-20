import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../core/device/device_provider.dart';
import '../../core/device/device_type.dart';

class PageHeader extends ConsumerWidget {
  final String title;

  const PageHeader({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceType = ref.watch(deviceProvider);
    final isMobile = deviceType == DeviceType.mobile;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        0,
        isMobile ? 0 : 20,
        0,
        10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMobile) const SizedBox(height: 20),

          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            height: 2,
            color: AppPalette.grey300,
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
