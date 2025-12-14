import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

  @override
  void initState() {
    super.initState();
    _selected = widget.initial;
  }

  Widget _button(ChallengeLevel level, String label, String iconUrl) {
    final bool active = _selected == level;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selected = level);
          widget.onChanged(level);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: active ? const Color.fromARGB(255, 255, 212, 167) : const Color(0xFFFFF9F2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: active ? const Color.fromARGB(255, 0, 0, 0) : Colors.grey.shade300,
              width: active ? 1 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.network(
                iconUrl, 
                width: 32, 
                height: 18,
                color: active ? const Color.fromARGB(221, 115, 166, 255) : Colors.grey[700],
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: active ? Colors.black87 : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.network(
              "https://zmkonnesatghhxwmujxa.supabase.co/storage/v1/object/public/website-assets/maze-1-svgrepo-com.svg", 
              width: 24, 
              height: 24,
              color: Colors.grey[800],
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
