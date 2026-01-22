import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

class FooterDesktop extends StatelessWidget {
  const FooterDesktop({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    const maxContentWidth = 1320.0;
    final horizontal = w >= 1320 ? 32.0 : w >= 700 ? 24.0 : 16.0;

    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    Widget link(String text) {
      return InkWell(
        onTap: () {}, // ✅ klickbar, aber macht nichts
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:isDarkTheme 
                  ? Theme.of(context).colorScheme.onSurface : Colors.black54,
                ),
          ),
        ),
      );
    }

    Widget col(String title, List<String> items) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDarkTheme? Theme.of(context).colorScheme.onSurface : Colors.black87,
                  ),
            ),
            const SizedBox(height: 10),
            ...items.map(link),
          ],
        ),
      );
    }

    Widget iconBtn(IconData icon) {
      return InkWell(
        onTap: () {}, // ✅ klickbar, aber macht nichts
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 18, color: isDarkTheme? Theme.of(context).colorScheme.onSurface : Colors.black54),
        ),
      );
    }

    return Container(
      color: isDarkTheme? AppPalette.grey900 : AppPalette.greyLightFooter,
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    col('ShareCook', const [
                      'Über uns',
                      'Bewerben Sie bei uns',
                      'Kontakt',
                      'Feedback',
                    ]),
                    const SizedBox(width: 24),
                    col('Rechtliches', const [
                      'Geschäftsbedingungen',
                      'AGB',
                      'Cookies',
                      'Copyright',
                    ]),
                    const SizedBox(width: 24),
                    col('Folgen Sie uns', const [
                      'Facebook',
                      'X (Twitter)',
                      'Instagram',
                      'Youtube',
                    ]),
                  ],
                ),
                const SizedBox(height: 34),
                Divider(color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      '© 2025 ShareCook – All rights reserved',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDarkTheme? Theme.of(context).colorScheme.onSurface : Colors.black54,
                          ),
                    ),
                    const Spacer(),
                    iconBtn(Icons.facebook),
                    iconBtn(Icons.close), // X / Twitter Placeholder
                    iconBtn(Icons.camera_alt), // Insta Placeholder
                    iconBtn(Icons.play_arrow), // YouTube Placeholder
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
