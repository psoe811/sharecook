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

    final onSurface = Theme.of(context).colorScheme.onSurface;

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

    Widget col(String title, List<String> items) {
      return SizedBox(
        width: 220, // ✅ feste Breite -> Spalten bleiben sauber zentriert
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center, // ✅ zentriert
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
      width: double.infinity, // ✅ Footer Hintergrund immer volle Breite
      color: isDarkTheme ? AppPalette.grey900 : AppPalette.greyLightFooter,
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            child: Column(
              children: [
                // ✅ Obere 3 Spalten: als zentrierte Gruppe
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

                // ✅ Divider wieder lang (volle Innenbreite)
                SizedBox(
                  width: double.infinity,
                  child: Divider(color: Colors.grey.shade300),
                ),

                const SizedBox(height: 16),

                // ✅ Bottom Row wieder mit großem Abstand links/rechts
                Row(
                  children: [
                    Text(
                      '© 2025 ShareCook – All rights reserved',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDarkTheme ? onSurface : Colors.black54,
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
