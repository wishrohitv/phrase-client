import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/languages.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_footer.dart';
import '../../../shared/widgets/decorative_background.dart';
import '../../../shared/widgets/trending_card.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discoverAsync = ref.watch(discoverProvider);
    final featured = ref.watch(featuredMovieProvider);
    final trending = ref.watch(trendingMoviesProvider);

    final screenW = MediaQuery.sizeOf(context).width;
    final backdropUrl = featured?.backdropUrl;

    // Loading state
    if (discoverAsync.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    // Error state
    if (discoverAsync.hasError) {
      return Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'Failed to load content',
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.invalidate(discoverProvider),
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

    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      body: DecorativeBackground(
        showTopShape: true,
        showBottomShape: true,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ──────────────────────────────────────────────────────────────
              // HERO SECTION
              // ──────────────────────────────────────────────────────────────
              if (featured != null) ...[
              SizedBox(
                width: double.infinity,
                height: 620,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Backdrop
                    backdropUrl != null
                        ? CachedNetworkImage(
                            imageUrl: backdropUrl,
                            fit: BoxFit.cover,
                            placeholder: (ctx, val) =>
                                Container(color: AppColors.ui02),
                            errorBuilder: (ctx, url, err) =>
                                Container(color: AppColors.ui02),
                          )
                        : Container(color: AppColors.ui02),

                    // Gradient scrim — bottom-to-transparent matching Stitch
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            AppColors.uiBackground,
                            Color(0x99161616),
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),

                    // Content pinned to bottom-left
                    Positioned(
                      left: 32,
                      right: 32,
                      bottom: 56,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // FEATURED tag
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.ui02,
                              border: Border.all(
                                color: AppColors.ui03,
                                width: 1,
                              ),
                            ),
                            child: const Text(
                              'FEATURED',
                              style: TextStyle(
                                fontFamily: 'IBM Plex Sans',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Title
                          Text(
                            featured.title,
                            style: TextStyle(
                              fontFamily: 'IBM Plex Sans',
                              fontSize: screenW > 600 ? 56 : 36,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.1,
                              letterSpacing: -1.0,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Synopsis — max width ~500
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 500),
                            child: Text(
                              featured.synopsis,
                              style: const TextStyle(
                                fontFamily: 'IBM Plex Sans',
                                fontSize: 15,
                                color: AppColors.onSurfaceVariant,
                                height: 1.6,
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // CTA buttons
                          Row(
                            children: [
                              // Primary — Start Learning
                              SizedBox(
                                height: 48,
                                child: ElevatedButton.icon(
                                  onPressed: () => context.push(
                                    AppRoutes.movieDetailPath(featured.id),
                                  ),
                                  icon: const Icon(
                                    Icons.play_arrow,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  label: const Text(
                                    'Start Learning',
                                    style: TextStyle(
                                      fontFamily: 'IBM Plex Sans',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(2),
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                  ),
                                ),
                              ),

                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ] else ...[
                const _EmptyHero(),
              ],

              // ──────────────────────────────────────────────────────────────
              // FILTERS
              // ──────────────────────────────────────────────────────────────
              const Padding(
                padding: EdgeInsets.fromLTRB(32, 28, 32, 0),
                child: _DiscoverFilters(),
              ),

              // ──────────────────────────────────────────────────────────────
              // TRENDING SECTION
              // ──────────────────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Trending for Vocabulary',
                          style: TextStyle(
                            fontFamily: 'IBM Plex Sans',
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.search),
                          child: const Text(
                            'Search titles',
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

                    // Divider below header
                    const SizedBox(height: 6),
                    const Divider(
                      color: AppColors.outlineVariant,
                      thickness: 1,
                      height: 1,
                    ),
                    const SizedBox(height: 16),

                    // Responsive grid — 2 cols on narrow, up to 5 on wide
                    if (trending.isEmpty)
                      const _NoTrending()
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = _columnCount(constraints.maxWidth);
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  childAspectRatio: 2 / 3,
                                ),
                            itemCount: trending.length,
                            itemBuilder: (context, i) {
                              final movie = trending[i];
                              return TrendingCard(
                                movie: movie,
                                onTap: () => context.push(
                                  AppRoutes.movieDetailPath(movie.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
                  ],
                ),
              ),

              // ──────────────────────────────────────────────────────────────
              // FOOTER
              // ──────────────────────────────────────────────────────────────
              const AppFooter(),
            ],
          ),
        ),
      ),
    );
  }

  int _columnCount(double width) {
    if (width >= 960) return 5;
    if (width >= 700) return 4;
    if (width >= 480) return 3;
    return 2;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filters
// ─────────────────────────────────────────────────────────────────────────────

class _DiscoverFilters extends ConsumerWidget {
  const _DiscoverFilters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = ref.watch(discoverTypeProvider);
    final featureType = ref.watch(discoverFeatureTypeProvider);
    final language = ref.watch(discoverLanguageProvider);
    final knownLanguage = kSubtitleLanguages.any((l) => l.code == language);
    final selectedLanguage = knownLanguage ? language : 'all';

    return Wrap(
      spacing: 16,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'BROWSE',
          style: TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ChoiceChip(
              label: 'Popular',
              selected: type == 'popular',
              onTap: () =>
                  ref.read(discoverTypeProvider.notifier).state = 'popular',
            ),
            const SizedBox(width: 6),
            _ChoiceChip(
              label: 'Latest',
              selected: type == 'latest',
              onTap: () =>
                  ref.read(discoverTypeProvider.notifier).state = 'latest',
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ChoiceChip(
              label: 'Movies',
              selected: featureType == 'movie',
              onTap: () =>
                  ref.read(discoverFeatureTypeProvider.notifier).state = 'movie',
            ),
            const SizedBox(width: 6),
            _ChoiceChip(
              label: 'Series',
              selected: featureType == 'tvshow',
              onTap: () => ref
                  .read(discoverFeatureTypeProvider.notifier)
                  .state = 'tvshow',
            ),
          ],
        ),
        Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.ui01,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: AppColors.divider),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedLanguage,
              dropdownColor: AppColors.ui02,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: AppColors.onSurfaceVariant,
              ),
              style: const TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
              items: [
                const DropdownMenuItem(
                  value: 'all',
                  child: Text('All languages'),
                ),
                ...kSubtitleLanguages.map(
                  (l) => DropdownMenuItem(value: l.code, child: Text(l.label)),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;
                ref.read(discoverLanguageProvider.notifier).state = value;
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.ui01,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _EmptyHero extends ConsumerWidget {
  const _EmptyHero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(32, 48, 32, 0),
      padding: const EdgeInsets.symmetric(vertical: 64),
      decoration: BoxDecoration(
        color: AppColors.ui01,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.movie_outlined,
            size: 56,
            color: AppColors.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          const Text(
            'No titles match these filters.',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try a different language or switch between movies and series.',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () {
              ref.read(discoverTypeProvider.notifier).state = 'popular';
              ref.read(discoverFeatureTypeProvider.notifier).state = 'movie';
              ref.read(discoverLanguageProvider.notifier).state = 'all';
            },
            child: const Text('Reset filters'),
          ),
        ],
      ),
    );
  }
}

class _NoTrending extends StatelessWidget {
  const _NoTrending();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          'Nothing to show for this selection yet.',
          style: TextStyle(
            fontFamily: 'IBM Plex Sans',
            fontSize: 13,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
