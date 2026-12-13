import 'package:flutter/material.dart';
import 'package:juslegal/core/core.dart';

class SectionLabel extends StatelessWidget {
  final String title;
  final String? number;
  final bool showDivider;

  const SectionLabel(
    this.title, {
    super.key,
    this.number,
    this.showDivider = false,
  });

  String _formatHeading(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;
    final hasLowercase = RegExp(r'[a-z]').hasMatch(trimmed);
    if (hasLowercase) return trimmed;
    const smallWords = {'and', 'of', 'the', 'for', 'in', 'to', 'with'};
    final words = trimmed.split(RegExp(r'\s+'));
    return List.generate(words.length, (index) {
      final word = words[index];
      if (word == 'AI' || word == 'RTI') return word;
      final lower = word.toLowerCase();
      if (index > 0 && smallWords.contains(lower)) return lower;
      return lower[0].toUpperCase() + lower.substring(1);
    }).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (number != null && number!.isNotEmpty) ...[
              Text(
                number!,
                style: const TextStyle(
                  color: AppColors.maroon,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                _formatHeading(title),
                style: const TextStyle(
                  fontFamily: 'NotoSerif',
                  fontFamilyFallback: ['Georgia', 'Times New Roman', 'serif'],
                  color: AppColors.deepNavy,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        if (showDivider) ...[
          const SizedBox(height: 8),
          const Divider(
            color: AppColors.divider,
            thickness: 1,
            height: 1,
          ),
        ],
      ],
    );
  }
}
