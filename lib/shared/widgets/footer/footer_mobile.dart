import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// Mobile footer for the ShareCook application.
///
/// This widget provides a compact, touch-friendly footer optimized for
/// small screens. Content is grouped into expandable sections to avoid
/// overwhelming the user with links.
///
/// ## Features
/// - Collapsible sections using [ExpansionTile]
/// - Tap-friendly link spacing
/// - Centered social media icons
/// - Copyright information displayed at the bottom
///
/// ## Layout notes
/// - Sections are separated by subtle dividers for visual clarity.
/// - ExpansionTile dividers are removed to keep the design clean.
/// - Colors adapt to the current theme (light/dark).
class FooterMobile extends StatelessWidget {
  /// Creates the mobile footer.
  const FooterMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final currentYear = DateTime.now().year;

    /// Builds a single clickable text link inside a footer section.
    Widget link(String text) {
      return InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDarkTheme
                      ? Theme.of(context).colorScheme.onSurface
                      : Colors.black54,
                ),
          ),
        ),
      );
    }

    /// Builds an expandable footer section with a title and link list.
    Widget section(String title, List<String> items) {
      return Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppPalette.grey200),
          ),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 0),
            childrenPadding:
                const EdgeInsets.only(left: 0, right: 0, bottom: 10),
            title: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDarkTheme
                        ? Theme.of(context).colorScheme.onSurface
                        : Colors.black87,
                  ),
            ),
            children: items.map(link).toList(),
          ),
        ),
      );
    }

    /// Builds a circular icon button for social links.
    Widget iconBtn(IconData icon) {
      return InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(
            icon,
            size: 18,
            color: isDarkTheme
                ? Theme.of(context).colorScheme.onSurface
                : Colors.black54,
          ),
        ),
      );
    }

    return Container(
      color: isDarkTheme
          ? Theme.of(context).colorScheme.surfaceContainer
          : AppPalette.greyLightFooter,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          section('ShareCook', const [
            'Über uns',
            'Bewerben Sie bei uns',
            'Kontakt',
            'Feedback',
          ]),
          section('Rechtliches', const [
            'Geschäftsbedingungen',
            'AGB',
            'Cookies',
            'Copyright',
          ]),
          section('Folgen Sie uns', const [
            'Facebook',
            'X (Twitter)',
            'Instagram',
            'Youtube',
          ]),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconBtn(Icons.facebook),
              iconBtn(Icons.close),
              iconBtn(Icons.camera_alt),
              iconBtn(Icons.play_arrow),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              '© $currentYear ShareCook – All rights reserved',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDarkTheme
                        ? Theme.of(context).colorScheme.onSurface
                        : Colors.black54,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
