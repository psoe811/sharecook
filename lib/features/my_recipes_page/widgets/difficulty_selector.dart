import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../shared/enums/challenge_level.dart';

class DifficultySelector extends StatefulWidget {
  final ChallengeLevel initial;
  final void Function(ChallengeLevel) onChanged;

  const DifficultySelector({
    super.key,
    this.initial = ChallengeLevel.medium,
    required this.onChanged,
  });

  @override
  State<DifficultySelector> createState() => _DifficultySelectorState();
}

class _DifficultySelectorState extends State<DifficultySelector> {
  late ChallengeLevel _selected;
  ChallengeLevel? _hoveredLevel;

  @override
  void initState() {
    super.initState();
    _selected = widget.initial;
  }

  Widget _button(ChallengeLevel level, String label, String iconUrl) {
    final bool active = _selected == level;
    final bool hovered = _hoveredLevel == level;
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: MouseRegion(
        onEnter: (_) => setState(() => _hoveredLevel = level),
        onExit: (_) => setState(() => _hoveredLevel = null),
        child: GestureDetector(
          onTap: () {
            setState(() => _selected = level);
            widget.onChanged(level);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: active 
               ?  AppPalette.primaryLight :
              (hovered 
                ? _getHoverColor(isDarkTheme) 
                : (isDarkTheme 
                    ? AppPalette.grey800 
                    : AppPalette.lightSand)),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: active 
                    ? AppPalette.grey400 
                    : (hovered 
                        ? AppPalette.primaryWithAlpha(0.5) 
                        : AppPalette.grey400),
                width: active ? 1 : 1,
              ),
              boxShadow: hovered 
                  ? [
                      BoxShadow(
                        color: AppPalette.greyWithAlpha(870, 0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      )
                    ] 
                  : [],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.network(
                  iconUrl, 
                  width: 32, 
                  height: 18,
                  color: active 
                      ? AppPalette.grey25 
                      : (hovered 
                          ? AppPalette.primary 
                          : (isDarkTheme 
                              ? AppPalette.grey25 
                              : AppPalette.grey700)),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    color: active 
                        ? AppPalette.grey870 
                        : (hovered 
                            ? AppPalette.primary 
                            : (isDarkTheme 
                                ? AppPalette.grey25 
                                : AppPalette.grey700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      )
    );
  }

   Color _getHoverColor(bool isDarkTheme) {
    return isDarkTheme
        ? AppPalette.grey700 
        : AppPalette.grey25; 
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.network(
              isDarkTheme ?
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/mazeDarkTheme.svg" :
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/maze-1-svgrepo-com.svg", 
              width: 24, 
              height: 24,
            ),
            const SizedBox(width: 8),
            const Text(
              "Schwierigkeit",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            _button(
              ChallengeLevel.easy, 
              "Einfach",
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_1_blue.png",
            ),
            _button(
              ChallengeLevel.medium, 
              "Mittel",
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_2_blue.png",
            ),
            _button(
              ChallengeLevel.hard, 
              "Schwierig",
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_3_blue.png",
            ),
          ],
        ),
        
        const SizedBox(height: 4),
        
      ],
    );
  }
}
