import 'package:flutter/material.dart';

import '../../core/models/vocab_term.dart';
import '../../core/theme/app_colors.dart';

class VocabTypeBadge extends StatelessWidget {
  final TermType type;
  final bool small;
  const VocabTypeBadge({super.key, required this.type, this.small = false});

  Color get _bg {
    return switch (type) {
      TermType.vocabulary => AppColors.tagCool.withValues(alpha: 0.15),
      TermType.idiom => AppColors.tagWarm.withValues(alpha: 0.15),
      TermType.literary => AppColors.tagPurple.withValues(alpha: 0.15),
      TermType.phrase => AppColors.tagGreen.withValues(alpha: 0.15),
    };
  }

  Color get _fg {
    return switch (type) {
      TermType.vocabulary => AppColors.tagCool,
      TermType.idiom => AppColors.tagWarm,
      TermType.literary => AppColors.tagPurple,
      TermType.phrase => AppColors.tagGreen,
    };
  }

  String get _label {
    return switch (type) {
      TermType.vocabulary => 'VOCAB',
      TermType.idiom => 'IDIOM',
      TermType.literary => 'LITERARY',
      TermType.phrase => 'PHRASE',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: small ? 9 : 10,
          fontWeight: FontWeight.w600,
          color: _fg,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
