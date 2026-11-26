import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/title/title.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/decorative_background.dart';

class TVShowEpisodesScreen extends ConsumerWidget {
  final String imdbId;
  final String languageCode;

  const TVShowEpisodesScreen({
    super.key,
    required this.imdbId,
    this.languageCode = 'en',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = TitleDetailsParams(
      id: imdbId,
      language: languageCode,
    );
    final titleAsync = ref.watch(titleDetailsProvider(params));

    if (titleAsync.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (titleAsync.hasError) {
      return Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: AppColors.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              const Text(
                'Failed to load episodes',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.invalidate(titleDetailsProvider),
                child: const Text(
                  'Retry',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final title = titleAsync.value?.title;
    if (title == null) {
      return const Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    final attr = title.attributes;

    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      body: DecorativeBackground(
        showBottomShape: true,
        child: CustomScrollView(
          slivers: [
            // ----------------------------------------------------------------
            // Title header
            // ----------------------------------------------------------------
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              backgroundColor: AppColors.uiBackground,
              leading: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColors.overlay,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back, size: 18),
                ),
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.discover),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (attr.imgUrl.isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: attr.imgUrl,
                        fit: BoxFit.cover,
                        placeholder: (ctx, val) => Container(color: AppColors.ui02),
                        errorBuilder: (ctx, url, err) => Container(color: AppColors.ui02),
                      ),
                    // Scrim
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x66000000), Color(0xFF161616)],
                          stops: [0.4, 1.0],
                        ),
                      ),
                    ),
                    // Title info at bottom
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            attr.title,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                attr.year?.toString() ?? '',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '·',
                                style: const TextStyle(color: AppColors.ui04),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${attr.seasonsCount} seasons',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: const Divider(height: 1, color: AppColors.divider),
              ),
            ),

            // ----------------------------------------------------------------
            // Episodes list
            // ----------------------------------------------------------------
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text('Episodes', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(width: 8),
                    Text(
                      '${attr.seasonsCount} seasons',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.ui05,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            ...attr.seasons.asMap().entries.map((seasonEntry) {
              final seasonNum = seasonEntry.key + 1;
              final season = seasonEntry.value;
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Season $seasonNum',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 8),
                      ...season.episodes.asMap().entries.map((episodeEntry) {
                        final episode = episodeEntry.value;
                        return EpisodeTile(
                          episode: episode,
                          seasonNumber: seasonNum,
                          imdbId: imdbId,
                          languageCode: languageCode,
                        );
                      }),
                    ],
                  ),
                ),
              );
            }),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------
// Episode list item
// ----------------------------------------------------------------
class EpisodeTile extends StatelessWidget {
  final Episode episode;
  final int seasonNumber;
  final String imdbId;
  final String languageCode;

  const EpisodeTile({
    super.key,
    required this.episode,
    required this.seasonNumber,
    required this.imdbId,
    required this.languageCode,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        context.push(
          '/movie/${episode.featureImdbId}?lang=$languageCode',
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.ui02,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.ui03,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Ep ${episode.episodeNumber}',
                  style: const TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      episode.title ?? 'Episode ${episode.episodeNumber}',
                      style: const TextStyle(
                        fontFamily: 'IBM Plex Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Season $seasonNumber • Episode ${episode.episodeNumber}',
                      style: const TextStyle(
                        fontFamily: 'IBM Plex Sans',
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
