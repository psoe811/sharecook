import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sharecook/core/theme/app_palette.dart';

import '../../core/device/device_provider.dart';
import '../../core/device/device_type.dart';

/// A reusable page header widget with responsive spacing and styling.
///
/// This widget provides a consistent header layout for application pages with:
/// - Large, bold title text
/// - Decorative underline for visual separation
/// - Responsive top padding (more on desktop, less on mobile)
/// - Consistent spacing and theming
///
/// The header is responsive and adjusts its layout based on device type:
/// - Desktop/Tablet: Extra top padding (20px) for visual balance
/// - Mobile: Minimal top padding to conserve screen space
///
/// Example usage:
/// ```dart
/// PageHeader(title: 'My Recipes')
/// ```
class PageHeader extends ConsumerWidget {
  // The title text to display in the header.
  ///
  /// Displayed in large, bold font. Should be concise and descriptive.
  final String title;

  /// Creates a [PageHeader] widget.
  ///
  /// The [title] parameter is required and specifies the header text.
  /// The [key] parameter is forwarded to the superclass constructor.
  const PageHeader({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Determine device type for responsive spacing
    final deviceType = ref.watch(deviceProvider);
    final isMobile = deviceType == DeviceType.mobile;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        0,
        isMobile ? 0 : 20, // Extra top padding on non-mobile devices
        0,
        10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Additional spacer for desktop/tablet
          if (!isMobile) const SizedBox(height: 20),

          // Main title
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          // Decorative underline
          Container(
            height: 2,
            color: AppPalette.grey100,
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
