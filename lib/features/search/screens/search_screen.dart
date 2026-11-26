import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart' hide Title;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/title/title.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/decorative_background.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _queryController;
  final _yearController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(
      text: ref.read(searchQueryProvider),
    );
    final year = ref.read(searchYearProvider);
    if (year != null) _yearController.text = year.toString();
  }

  @override
  void dispose() {
    _queryController.dispose();
    _yearController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final query = _queryController.text.trim();
    ref.read(searchQueryProvider.notifier).state = query;
    ref.read(searchYearProvider.notifier).state = int.tryParse(
      _yearController.text.trim(),
    );
    _focusNode.unfocus();
  }

  void _setType(String? type) {
    ref.read(searchTypeProvider.notifier).state = type;
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(searchResultsProvider);
    final selectedType = ref.watch(searchTypeProvider);
    final query = ref.watch(searchQueryProvider).trim();

    // The top navigation bar writes the query into the provider; keep the
    // local text field in sync when the user starts a new search from there.
    ref.listen<String>(searchQueryProvider, (prev, next) {
      if (_queryController.text != next) {
        _queryController.text = next;
      }
    });
    ref.listen<int?>(searchYearProvider, (prev, next) {
      final text = next?.toString() ?? '';
      if (_yearController.text != text) _yearController.text = text;
    });

    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      body: DecorativeBackground(
        showTopShape: true,
        showBottomShape: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 32, 32, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Search',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 28,
                  fontWeight: FontWeight.w300,
                  letterSpacing: -0.5,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Find a film or series, then learn the phrases hiding inside it.',
                style: TextStyle(
                  fontFamily: 'IBM Plex Sans',
                  fontSize: 14,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: TextField(
                        controller: _queryController,
                        focusNode: _focusNode,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _submit(),
                        style: const TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search titles (min. 3 characters)…',
                          hintStyle: const TextStyle(
                            fontFamily: 'IBM Plex Sans',
                            fontSize: 14,
                            color: AppColors.onSurfaceVariant,
                          ),
                          filled: true,
                          fillColor: AppColors.ui02,
                          prefixIcon: const Icon(
                            Icons.search,
                            size: 20,
                            color: AppColors.onSurfaceVariant,
                          ),
                          suffixIcon: _queryController.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                  onPressed: () {
                                    _queryController.clear();
                                    setState(() {});
                                    _submit();
                                  },
                                ),
                          border: const OutlineInputBorder(),
                          enabledBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.ui04),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.primary),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 140,
                    height: 48,
                    child: TextField(
                      controller: _yearController,
                      keyboardType: TextInputType.number,
                      onSubmitted: (_) => _submit(),
                      style: const TextStyle(
                        fontFamily: 'IBM Plex Sans',
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Year',
                        hintStyle: TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 14,
                          color: AppColors.onSurfaceVariant,
                        ),
                        filled: true,
                        fillColor: AppColors.ui02,
                        border: OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.ui04),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.primary),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                      ),
                      child: const Text(
                        'Search',
                        style: TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  _TypeChip(
                    label: 'All',
                    selected: selectedType == null,
                    onTap: () => _setType(null),
                  ),
                  const SizedBox(width: 8),
                  _TypeChip(
                    label: 'Movies',
                    selected: selectedType == 'movie',
                    onTap: () => _setType('movie'),
                  ),
                  const SizedBox(width: 8),
                  _TypeChip(
                    label: 'Series',
                    selected: selectedType == 'tvshow',
                    onTap: () => _setType('tvshow'),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Expanded(
                child: query.length < 3
                    ? const _Prompt()
                    : resultsAsync.when(
                        data: (results) {
                          if (results.isEmpty) {
                            return const _NoResults();
                          }
                          return LayoutBuilder(
                            builder: (context, constraints) {
                              return GridView.builder(
                                padding: const EdgeInsets.only(bottom: 32),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: _columnCount(
                                        constraints.maxWidth,
                                      ),
                                      crossAxisSpacing: 14,
                                      mainAxisSpacing: 14,
                                      childAspectRatio: 0.58,
                                    ),
                                itemCount: results.length,
                                itemBuilder: (context, index) {
                                  final title = results[index];
                                  return _TitleResultCard(
                                    title: title,
                                    onTap: () => context.push(
                                      AppRoutes.movieDetailPath(title.id),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                        loading: () => const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                        error: (error, stack) => _SearchError(
                          message: uiErrorMessage(error),
                          onRetry: () => ref.invalidate(searchResultsProvider),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _columnCount(double width) {
    if (width >= 1100) return 6;
    if (width >= 900) return 5;
    if (width >= 700) return 4;
    if (width >= 480) return 3;
    return 2;
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _TitleResultCard extends StatelessWidget {
  final Title title;
  final VoidCallback onTap;

  const _TitleResultCard({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final attr = title.attributes;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.ui01,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: AppColors.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (attr.imgUrl.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: attr.imgUrl,
                      fit: BoxFit.cover,
                      placeholder: (ctx, val) =>
                          Container(color: AppColors.ui02),
                      errorBuilder: (ctx, url, err) =>
                          Container(color: AppColors.ui02),
                    )
                  else
                    Container(color: AppColors.ui02),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.uiBackground.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        title.type == 'tvshow' ? 'SERIES' : 'MOVIE',
                        style: const TextStyle(
                          fontFamily: 'IBM Plex Sans',
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attr.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'IBM Plex Sans',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (attr.year != null) '${attr.year}',
                      title.type == 'tvshow'
                          ? '${attr.seasonsCount} seasons'
                          : '${attr.subtitlesCount} subtitles',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'IBM Plex Sans',
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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

class _Prompt extends StatelessWidget {
  const _Prompt();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search,
            size: 56,
            color: AppColors.onSurfaceVariant,
          ),
          SizedBox(height: 16),
          Text(
            'Type at least 3 characters to search.',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 15,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.movie_filter_outlined,
            size: 56,
            color: AppColors.onSurfaceVariant,
          ),
          SizedBox(height: 16),
          Text(
            'No titles matched your search.',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 15,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Try a shorter query or remove the year filter.',
            style: TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 13,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _SearchError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            size: 48,
            color: AppColors.supportError,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'IBM Plex Sans',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
