import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/constants/languages.dart';
import '../../../core/models/title/title.dart';
import '../../../core/models/translation.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/decorative_background.dart';

class MovieDetailScreen extends ConsumerStatefulWidget {
  final String imdbId;
  final String languageCode;
  final bool byImdb;

  const MovieDetailScreen({
    super.key,
    required this.imdbId,
    this.languageCode = 'en',
    this.byImdb = false,
  });

  @override
  ConsumerState<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends ConsumerState<MovieDetailScreen> {
  late String _language;

  @override
  void initState() {
    super.initState();
    _language = widget.languageCode;
  }

  TitleDetailsParams get _params => TitleDetailsParams(
    id: widget.imdbId,
    language: _language,
    byImdb: widget.byImdb,
  );

  @override
  Widget build(BuildContext context) {
    final detailsAsync = ref.watch(titleDetailsProvider(_params));
    final theme = Theme.of(context);

    if (detailsAsync.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (detailsAsync.hasError) {
      return Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: _ErrorView(
          message: uiErrorMessage(detailsAsync.error ?? 'Unknown error'),
          onRetry: () => ref.invalidate(titleDetailsProvider(_params)),
        ),
      );
    }

    final data = detailsAsync.value;
    if (data == null) {
      return const Scaffold(
        backgroundColor: AppColors.uiBackground,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    final title = data.title;
    final attr = title.attributes;
    final isTVShow = title.type == 'tvshow';

    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      body: DecorativeBackground(
        showBottomShape: true,
        child: CustomScrollView(
          slivers: [
            // ── Backdrop + title header ────────────────────────────────────
            SliverAppBar(
              expandedHeight: 300,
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
                        placeholder: (ctx, val) => Shimmer.fromColors(
                          baseColor: AppColors.ui02,
                          highlightColor: AppColors.ui03,
                          child: Container(color: AppColors.ui02),
                        ),
                        errorBuilder: (ctx, url, err) =>
                            Container(color: AppColors.ui02),
                      ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x55000000), Color(0xFF161616)],
                          stops: [0.3, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 18,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _Badge(
                                label: isTVShow ? 'SERIES' : 'MOVIE',
                                color: AppColors.primary,
                              ),
                              if (isTVShow)
                                _Badge(
                                  label: '${attr.seasonsCount} SEASONS',
                                  color: AppColors.tagPurple,
                                )
                              else if (attr.year != null)
                                _Badge(
                                  label: '${attr.year}',
                                  color: AppColors.onSurfaceVariant,
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            attr.title,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 34,
                              height: 1.1,
                            ),
                          ),
                          if (attr.originalTitle != null &&
                              attr.originalTitle != attr.title) ...[
                            const SizedBox(height: 4),
                            Text(
                              attr.originalTitle ?? '',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.menu_book_outlined,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${attr.subtitlesCount} subtitle tracks',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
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
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(height: 1, color: AppColors.divider),
              ),
            ),

            // ── Details + language picker ─────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LanguagePicker(
                      value: _language,
                      onChanged: (code) {
                        if (code == null || code == _language) return;
                        setState(() => _language = code);
                      },
                    ),
                    const SizedBox(height: 20),
                    _MetadataTable(attributes: attr, type: title.type),
                  ],
                ),
              ),
            ),

            // ── Episodes ──────────────────────────────────────────────────
            if (isTVShow && attr.seasons.isNotEmpty) ...[
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text('Episodes', style: theme.textTheme.titleMedium),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final season = attr.seasons[index];
                      return _SeasonBlock(
                        season: season,
                        fallbackIndex: index,
                        language: _language,
                      );
                    },
                    childCount: attr.seasons.length,
                  ),
                ),
              ),
            ],

            // ── Phrases ───────────────────────────────────────────────────
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Phrases & expressions',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '${data.translations.length} extracted',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.ui05,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 4)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Learning ${languageByCode(_language).label} subtitles · '
                  'explained in your native language',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            if (data.translationsError != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _PhrasesError(
                    message: data.translationsError ?? '',
                    onRetry: () =>
                        ref.invalidate(titleDetailsProvider(_params)),
                  ),
                ),
              )
            else if (data.translations.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: _EmptyPhrases(),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TranslationCard(
                        translation: data.translations[index],
                      ),
                    ),
                    childCount: data.translations.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Language picker
// ─────────────────────────────────────────────────────────────────────────────

class _LanguagePicker extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;

  const _LanguagePicker({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.ui01,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(2),
            ),
            child: const Icon(
              Icons.translate,
              size: 18,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Subtitle language',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Phrases are generated from this subtitle track.',
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans',
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              dropdownColor: AppColors.ui02,
              style: const TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
              items: kSubtitleLanguages
                  .map(
                    (lang) => DropdownMenuItem(
                      value: lang.code,
                      child: Text(lang.label),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Metadata
// ─────────────────────────────────────────────────────────────────────────────

class _MetadataTable extends StatelessWidget {
  final Attributes attributes;
  final String type;

  const _MetadataTable({required this.attributes, required this.type});

  @override
  Widget build(BuildContext context) {
    final rows = <MapEntry<String, String>>[
      if (attributes.year != null)
        MapEntry('Year', attributes.year.toString()),
      MapEntry(
        'Type',
        type == 'tvshow' ? 'TV series' : 'Movie',
      ),
      if (attributes.seasonsCount > 0)
        MapEntry('Seasons', '${attributes.seasonsCount}'),
      MapEntry('Subtitles', '${attributes.subtitlesCount}'),
      if (attributes.imdbId != null)
        MapEntry('IMDb', 'tt${attributes.imdbId}'),
      if (attributes.tmdbId != null)
        MapEntry('TMDb', '${attributes.tmdbId}'),
      if (attributes.titleAka.isNotEmpty)
        MapEntry('Also known as', attributes.titleAka.join(', ')),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.ui01,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: rows
            .map(
              (row) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 130,
                      child: Text(
                        row.key,
                        style: const TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        row.value,
                        style: const TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 12,
                          height: 1.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Seasons + episodes
// ─────────────────────────────────────────────────────────────────────────────

class _SeasonBlock extends StatelessWidget {
  final Season season;
  final int fallbackIndex;
  final String language;

  const _SeasonBlock({
    required this.season,
    required this.fallbackIndex,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final seasonNumber = season.seasonNumber == 0
        ? fallbackIndex + 1
        : season.seasonNumber;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.ui01,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Season $seasonNumber',
            style: const TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ...season.episodes.map(
            (episode) => _EpisodeRow(
              episode: episode,
              seasonNumber: seasonNumber,
              language: language,
            ),
          ),
        ],
      ),
    );
  }
}

class _EpisodeRow extends StatelessWidget {
  final Episode episode;
  final int seasonNumber;
  final String language;

  const _EpisodeRow({
    required this.episode,
    required this.seasonNumber,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        context.push(
          AppRoutes.movieDetailPath(
            '${episode.featureImdbId}',
            lang: language,
            byImdb: true,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.ui02,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: AppColors.ui03),
              ),
              child: Text(
                'S${seasonNumber.toString().padLeft(2, '0')}'
                'E${episode.episodeNumber.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                episode.title ?? 'Episode ${episode.episodeNumber}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Phrases
// ─────────────────────────────────────────────────────────────────────────────

class _TranslationCard extends StatefulWidget {
  final Translation translation;
  const _TranslationCard({required this.translation});

  @override
  State<_TranslationCard> createState() => _TranslationCardState();
}

class _TranslationCardState extends State<_TranslationCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.translation;
    final hasMore =
        t.explanation.isNotEmpty ||
        (t.contextNote?.isNotEmpty ?? false) ||
        t.usage.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.ui01,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        t.originalSentenceOrWord,
                        style: const TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _Badge(
                      label: t.difficultyLabel,
                      color: _difficultyColor(t.difficultyLevel),
                    ),
                  ],
                ),
                if (t.canonicalForm.isNotEmpty &&
                    t.canonicalForm != t.originalSentenceOrWord) ...[
                  const SizedBox(height: 4),
                  Text(
                    t.canonicalForm,
                    style: const TextStyle(
                      fontFamily: 'IBM Plex Sans',
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (t.sourceSentence.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        left: BorderSide(color: AppColors.primary, width: 2),
                      ),
                    ),
                    child: Text(
                      t.sourceSentence,
                      style: const TextStyle(
                        fontFamily: 'IBM Plex Sans',
                        fontSize: 12,
                        height: 1.5,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _Badge(
                      label: t.categoryLabel,
                      color: AppColors.tagCool,
                    ),
                    for (final register in t.speechRegister.take(2))
                      _Badge(
                        label: register,
                        color: AppColors.tagPurple,
                      ),
                    for (final tone in t.tone.take(2))
                      _Badge(label: tone, color: AppColors.tagWarm),
                    _Badge(
                      label: '${t.confidence} confidence',
                      color: t.confidence == 'high'
                          ? AppColors.supportSuccess
                          : AppColors.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (hasMore) ...[
            const Divider(height: 1, color: AppColors.divider),
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Text(
                      _expanded ? 'Hide explanation' : 'Show explanation',
                      style: const TextStyle(
                        fontFamily: 'IBM Plex Sans',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
            if (_expanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (t.explanation.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      ...t.explanation.map(
                        (line) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Icon(
                                  Icons.circle,
                                  size: 4,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  line,
                                  style: const TextStyle(
                                    fontFamily: 'IBM Plex Sans',
                                    fontSize: 12,
                                    height: 1.6,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (t.contextNote != null && t.contextNote!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.ui02,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          t.contextNote ?? '',
                          style: const TextStyle(
                            fontFamily: 'IBM Plex Sans',
                            fontSize: 12,
                            height: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                    if (t.usage.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'USAGE',
                        style: TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 10,
                          letterSpacing: 0.8,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...t.usage.map(
                        (u) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontFamily: 'IBM Plex Sans',
                                fontSize: 12,
                                height: 1.5,
                                color: AppColors.textPrimary,
                              ),
                              children: [
                                TextSpan(
                                  text: '${u.type}: ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                TextSpan(text: u.explanation),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Color _difficultyColor(String level) {
    return switch (level.toLowerCase()) {
      'easy' => AppColors.supportSuccess,
      'hard' => AppColors.supportError,
      _ => AppColors.supportWarning,
    };
  }
}

class _EmptyPhrases extends StatelessWidget {
  const _EmptyPhrases();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ui01,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.divider),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.translate_outlined,
            size: 32,
            color: AppColors.onSurfaceVariant,
          ),
          SizedBox(height: 10),
          Text(
            'No phrases are available for this language yet.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Try another subtitle language above.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhrasesError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _PhrasesError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.supportError.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: AppColors.supportError.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.error_outline,
                size: 16,
                color: AppColors.supportError,
              ),
              SizedBox(width: 6),
              Text(
                'Could not load phrases',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.supportError,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 12,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'The first request for a title can take a minute while the '
            'backend downloads and analyses the subtitle.',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 11,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bits
// ─────────────────────────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'IBM Plex Sans',
          fontSize: 9,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: color,
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 56,
              color: AppColors.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to load this title',
              style: TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'IBM Plex Sans',
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
            TextButton(
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.discover),
              child: const Text('Go back'),
            ),
          ],
        ),
      ),
    );
  }
}
