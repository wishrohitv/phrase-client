import 'package:flutter/material.dart';
import '../../../core/models/vocab_term.dart';
import '../../../core/theme/app_colors.dart';

class DeckStatsBar extends StatelessWidget {
  final List<VocabTerm> deck;
  const DeckStatsBar({super.key, required this.deck});

  @override
  Widget build(BuildContext context) {
    final byLevel = <DifficultyLevel, int>{};
    final byType = <TermType, int>{};

    for (final t in deck) {
      byLevel[t.level] = (byLevel[t.level] ?? 0) + 1;
      byType[t.type] = (byType[t.type] ?? 0) + 1;
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ui01,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider, width: 0.5),
      ),
      child: Row(
        children: [
          _Stat(
            value: '${deck.length}',
            label: 'TERMS',
            color: AppColors.primary,
          ),
          _StatDivider(),
          _Stat(
            value: '${byLevel[DifficultyLevel.c2] ?? 0}',
            label: 'C2',
            color: AppColors.tagPurple,
          ),
          _StatDivider(),
          _Stat(
            value: '${byLevel[DifficultyLevel.c1] ?? 0}',
            label: 'C1',
            color: AppColors.tagCool,
          ),
          _StatDivider(),
          _Stat(
            value: '${byType[TermType.idiom] ?? 0}',
            label: 'IDIOMS',
            color: AppColors.tagWarm,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _Stat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w300,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppColors.ui05,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 0.5,
      height: 32,
      color: AppColors.divider,
    );
  }
}
