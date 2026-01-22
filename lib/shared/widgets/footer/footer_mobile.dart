import 'package:flutter/material.dart';
import 'package:sharecook/core/theme/app_palette.dart';

class FooterMobile extends StatelessWidget {
  const FooterMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    Widget link(String text) {
      return InkWell(
        onTap: () {}, // klickbar, aber macht nichts
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDarkTheme? Theme.of(context).colorScheme.onSurface : Colors.black54,
                ),
          ),
        ),
      );
    }

    Widget section(String title, List<String> items) {
      return Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppPalette.grey200),
          ),
        ),
        child: Theme(
          // nimmt den Default Divider von ExpansionTile raus
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 0),
            childrenPadding: const EdgeInsets.only(left: 0, right: 0, bottom: 10),
            title: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDarkTheme? Theme.of(context).colorScheme.onSurface : Colors.black87,
                  ),
            ),
            children: items.map(link).toList(),
          ),
        ),
      );
    }

    Widget iconBtn(IconData icon) {
      return InkWell(
        onTap: () {}, // klickbar, aber macht nichts
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 18, color: isDarkTheme? Theme.of(context).colorScheme.onSurface : Colors.black54),
        ),
      );
    }

    return Container(
      color: isDarkTheme? Theme.of(context).colorScheme.surfaceContainer : AppPalette.greyLightFooter,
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
              iconBtn(Icons.close), // X Placeholder
              iconBtn(Icons.camera_alt), // Instagram Placeholder
              iconBtn(Icons.play_arrow), // YouTube Placeholder
            ],
          ),

          const SizedBox(height: 14),

          Center(
            child: Text(
              '© 2025 ShareCook – All rights reserved',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDarkTheme? Theme.of(context).colorScheme.onSurface :  Colors.black54,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
