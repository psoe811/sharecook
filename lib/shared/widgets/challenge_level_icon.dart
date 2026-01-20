import 'package:flutter/material.dart';
import '../enums/challenge_level.dart';

class ChallengeLevelIcon extends StatelessWidget {
  final ChallengeLevel level;
  final double width;
  final double height;
  final double fallbackFontSize;

  const ChallengeLevelIcon({
    super.key,
    required this.level,
    this.width = 30,
    this.height = 15,
    this.fallbackFontSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      _iconUrl(level),
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          challengeLevelLabel(level),
          style: TextStyle(fontSize: fallbackFontSize),
        ),
      ),
    );
  }

  String _iconUrl(ChallengeLevel difficulty) {
    switch (difficulty) {
      case ChallengeLevel.easy:
        return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_1.png';
      case ChallengeLevel.medium:
        return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_2.png';
      case ChallengeLevel.hard:
        return 'https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/level_3.png';
    }
  }

  String challengeLevelLabel(ChallengeLevel level) {
    switch (level) {
      case ChallengeLevel.easy:
        return 'Einfach';
      case ChallengeLevel.medium:
        return 'Mittel';
      case ChallengeLevel.hard:
        return 'Schwer';
    }
  }
}
