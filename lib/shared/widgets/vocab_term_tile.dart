import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/vocab_term.dart';
import '../../core/providers/app_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'difficulty_badge.dart';
import 'vocab_type_badge.dart';

class VocabTermTile extends ConsumerWidget {
  final VocabTerm term;
  final bool showSaveButton;

  const VocabTermTile({
    super.key,
    required this.term,
    this.showSaveButton = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved = ref.watch(deckProvider.notifier).isSaved(term.id);
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => context.push(AppRoutes.vocabDetailPath(term.id)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.ui01,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Term + part of speech
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(term.term, style: theme.textTheme.titleMedium),
                      const SizedBox(width: 8),
                      Text(
                        term.partOfSpeech,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: AppColors.ui05,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Badges row
                  Row(
                    children: [
                      VocabTypeBadge(type: term.type, small: true),
                      const SizedBox(width: 6),
                      LevelBadge(level: term.level),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Definition preview
                  Text(
                    term.definition,
                    style: theme.textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (showSaveButton) ...[
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () =>
                    ref.read(deckProvider.notifier).toggleSave(term),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    key: ValueKey(isSaved),
                    color: isSaved ? AppColors.primary : AppColors.ui05,
                    size: 22,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
