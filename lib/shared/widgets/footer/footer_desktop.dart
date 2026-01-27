import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

/// Desktop footer for the ShareCook application.
///
/// This widget renders the footer section for large screens with:
/// - three centered link columns ("ShareCook", "Legal", "Follow us")
/// - a full-width divider within the constrained content area
/// - a bottom row containing copyright text and social icons
///
/// ## Layout notes
/// - The footer background always spans the full width.
/// - Content is centered and constrained to a maximum width for readability.
/// - Columns have fixed widths to keep the group visually centered and aligned.
/// - Spacing adapts slightly to screen width via responsive horizontal padding.
///
/// ## Theming
/// The footer adapts text/icon colors based on the current theme brightness.
class FooterDesktop extends StatelessWidget {
  /// Creates the desktop footer.
  const FooterDesktop({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    const maxContentWidth = 1320.0;
    final horizontal = w >= 1320 ? 32.0 : w >= 700 ? 24.0 : 16.0;

    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final currentYear = DateTime.now().year;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    /// Builds a single text link entry used in footer columns.
    Widget link(String text) {
      return InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDarkTheme ? onSurface : Colors.black54,
                ),
          ),
        ),
      );
    }

    /// Builds a centered footer column containing a title and multiple links.
    ///
    /// A fixed width is used to keep all columns visually aligned.
    Widget col(String title, List<String> items) {
      return SizedBox(
        width: 220,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDarkTheme ? onSurface : Colors.black87,
                  ),
            ),
            const SizedBox(height: 10),
            ...items.map(link),
          ],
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
            color: isDarkTheme ? onSurface : Colors.black54,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      color: isDarkTheme ? AppPalette.grey900 : AppPalette.greyLightFooter,
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    col('ShareCook', const [
                      'Über uns',
                      'Bewerben Sie bei uns',
                      'Kontakt',
                      'Feedback',
                    ]),
                    const SizedBox(width: 120),
                    col('Rechtliches', const [
                      'Geschäftsbedingungen',
                      'AGB',
                      'Cookies',
                      'Copyright',
                    ]),
                    const SizedBox(width: 120),
                    col('Folgen Sie uns', const [
                      'Facebook',
                      'X (Twitter)',
                      'Instagram',
                      'Youtube',
                    ]),
                  ],
                ),
                const SizedBox(height: 34),
                SizedBox(
                  width: double.infinity,
                  child: Divider(color: Colors.grey.shade300),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      '© $currentYear ShareCook – All rights reserved',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDarkTheme ? onSurface : Colors.black54,
                          ),
                    ),

                    const Spacer(),
                    iconBtn(Icons.facebook),
                    iconBtn(Icons.close),
                    iconBtn(Icons.camera_alt),
                    iconBtn(Icons.play_arrow),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
