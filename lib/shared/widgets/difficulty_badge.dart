import 'package:flutter/material.dart';

import '../../core/models/movie.dart';
import '../../core/models/vocab_term.dart';
import '../../core/theme/app_colors.dart';

class DifficultyBandBadge extends StatelessWidget {
  final DifficultyBand difficulty;
  const DifficultyBandBadge({super.key, required this.difficulty});

  Color get _color {
    return switch (difficulty) {
      DifficultyBand.intermediate => AppColors.tagGreen,
      DifficultyBand.advanced => AppColors.tagCool,
      DifficultyBand.mastery => AppColors.tagPurple,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: _color.withValues(alpha: 0.4), width: 0.5),
      ),
      child: Text(
        switch (difficulty) {
          DifficultyBand.intermediate => 'INTERMEDIATE',
          DifficultyBand.advanced => 'ADVANCED',
          DifficultyBand.mastery => 'MASTERY',
        },
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: _color,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class LevelBadge extends StatelessWidget {
  final DifficultyLevel level;
  const LevelBadge({super.key, required this.level});

  Color get _color {
    return switch (level) {
      DifficultyLevel.b2 => AppColors.tagGreen,
      DifficultyLevel.c1 => AppColors.tagCool,
      DifficultyLevel.c2 => AppColors.tagPurple,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: _color.withValues(alpha: 0.4), width: 0.5),
      ),
      child: Text(
        level.name.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: _color,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
