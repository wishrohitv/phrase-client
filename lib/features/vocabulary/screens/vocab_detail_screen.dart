import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/data/mock_data.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/decorative_background.dart';
import '../../../shared/widgets/difficulty_badge.dart';
import '../../../shared/widgets/vocab_type_badge.dart';

class VocabDetailScreen extends ConsumerWidget {
  final String termId;
  const VocabDetailScreen({super.key, required this.termId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final term = MockData.termById(termId);
    final theme = Theme.of(context);

    if (term == null) {
      return Scaffold(
        backgroundColor: AppColors.uiBackground,
        appBar: AppBar(),
        body: const Center(child: Text('Term not found')),
      );
    }

    final scene = MockData.sceneById(term.sceneId);
    final movie = MockData.movieById(term.movieId);
    final isSaved = ref.watch(deckProvider.notifier).isSaved(term.id);

    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      appBar: AppBar(
        backgroundColor: AppColors.uiBackground,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.discover),
        ),
        title: Text('Vocabulary', style: theme.textTheme.titleMedium),
        actions: [
          // Save to Deck button
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => ref.read(deckProvider.notifier).toggleSave(term),
              icon: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                size: 18,
                color: isSaved ? AppColors.primary : AppColors.ui05,
              ),
              label: Text(
                isSaved ? 'Saved' : 'Save',
                style: TextStyle(
                  color: isSaved ? AppColors.primary : AppColors.ui05,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.divider),
        ),
      ),
      body: DecorativeBackground(
        showTopShape: true,
        showBottomShape: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ----------------------------------------------------------------
              // Term header
              // ----------------------------------------------------------------
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          term.term,
                          style: theme.textTheme.displayMedium?.copyWith(
                            fontSize: 36,
                            fontWeight: FontWeight.w300,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          term.partOfSpeech,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: AppColors.ui05,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Badges
              Row(
                children: [
                  VocabTypeBadge(type: term.type),
                  const SizedBox(width: 8),
                  LevelBadge(level: term.level),
                  if (movie != null) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.movie_outlined,
                      size: 12,
                      color: AppColors.ui05,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      movie.title,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.ui05,
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 24),
              Divider(color: AppColors.divider),
              const SizedBox(height: 24),

              // ----------------------------------------------------------------
              // Definition
              // ----------------------------------------------------------------
              _SectionLabel(label: 'Definition'),
              const SizedBox(height: 10),
              Text(
                term.definition,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.7,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 28),

              // ----------------------------------------------------------------
              // Scene still + context quote
              // ----------------------------------------------------------------
              if (scene != null) ...[
                _SectionLabel(label: 'In Context'),
                const SizedBox(height: 12),
                if (scene.stillImageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: CachedNetworkImage(
                        imageUrl: scene.stillImageUrl ?? '',
                        fit: BoxFit.cover,
                        placeholder: (ctx, val) => Shimmer.fromColors(
                          baseColor: AppColors.ui02,
                          highlightColor: AppColors.ui03,
                          child: Container(color: AppColors.ui02),
                        ),
                        errorBuilder: (ctx, url, err) =>
                            Container(color: AppColors.ui02),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                // Scene metadata
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 12,
                      color: AppColors.ui05,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      term.timestamp,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (scene.setting != null) ...[
                      const SizedBox(width: 8),
                      Text('·', style: const TextStyle(color: AppColors.ui04)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          scene.setting ?? '',
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
              ],

              // Context quote
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.ui01,
                  borderRadius: BorderRadius.circular(2),
                  border: Border(
                    left: BorderSide(color: AppColors.primary, width: 3),
                  ),
                ),
                child: Text(
                  '"${term.contextQuote}"',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ----------------------------------------------------------------
              // Cultural Note
              // ----------------------------------------------------------------
              if (term.culturalNote != null) ...[
                _SectionLabel(label: 'Cultural Note'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          term.culturalNote ?? '',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
              ],

              // ----------------------------------------------------------------
              // Example sentence
              // ----------------------------------------------------------------
              if (term.exampleSentence != null) ...[
                _SectionLabel(label: 'Example'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.ui01,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    term.exampleSentence ?? '',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.ui05,
        letterSpacing: 1.2,
      ),
    );
  }
}
