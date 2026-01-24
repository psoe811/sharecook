import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sharecook/core/theme/app_palette.dart';
import '../../../shared/enums/challenge_level.dart';

/// Interactive difficulty selector for recipe creation/editing.
///
/// Allows users to select the challenge level (easy, medium, hard)
/// for a recipe. Features visual feedback with theme-aware styling,
/// hover effects, and dynamic icon coloring.
///
/// ## Features
/// - Three difficulty levels with descriptive labels
/// - Visual feedback on selection and hover
/// - Theme-aware colors (light/dark mode)
/// - Animated transitions between states
/// - Custom SVG/icons for each difficulty level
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

  /// Builds a selectable button for a specific difficulty level.
  ///
  /// Creates an interactive button with icon, label, and visual feedback
  /// for selection and hover states. Uses theme-aware colors and animations.
  ///
  /// [level] The difficulty level this button represents
  /// [label] Display text for the level (e.g., "Einfach")
  /// [iconUrl] URL to the level's icon image
  /// Returns: Animated container with interactive behavior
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

  /// Returns the appropriate hover background color based on theme.
  ///
  /// [isDarkTheme] Whether dark theme is currently active
  /// Returns: Color for hover state background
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

        // Difficulty level buttons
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
