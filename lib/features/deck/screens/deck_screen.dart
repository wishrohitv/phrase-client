import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/decorative_background.dart';
import '../../../shared/widgets/vocab_term_tile.dart';
import '../widgets/deck_empty_state.dart';
import '../widgets/deck_stats_bar.dart';

class DeckScreen extends ConsumerWidget {
  const DeckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredDeck = ref.watch(filteredDeckProvider);
    final fullDeck = ref.watch(deckProvider);
    final searchQuery = ref.watch(deckSearchQueryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.uiBackground,
      body: DecorativeBackground(
        showTopShape: true,
        child: CustomScrollView(
          slivers: [
            // ----------------------------------------------------------------
            // App Bar
            // ----------------------------------------------------------------
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.uiBackground,
              title: Text('My Deck', style: theme.textTheme.titleLarge),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(height: 1, color: AppColors.divider),
              ),
            ),

            // ----------------------------------------------------------------
            // Stats bar (only when deck has items)
            // ----------------------------------------------------------------
            if (fullDeck.isNotEmpty)
              SliverToBoxAdapter(child: DeckStatsBar(deck: fullDeck)),

            // ----------------------------------------------------------------
            // Search field
            // ----------------------------------------------------------------
            if (fullDeck.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: TextField(
                    onChanged: (v) =>
                        ref.read(deckSearchQueryProvider.notifier).state = v,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search your deck…',
                      prefixIcon: const Icon(Icons.search, size: 18),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 16),
                              onPressed: () =>
                                  ref
                                          .read(
                                            deckSearchQueryProvider.notifier,
                                          )
                                          .state =
                                      '',
                            )
                          : null,
                    ),
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // ----------------------------------------------------------------
            // Content
            // ----------------------------------------------------------------
            if (fullDeck.isEmpty)
              const SliverFillRemaining(child: DeckEmptyState())
            else if (filteredDeck.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.search_off,
                        size: 40,
                        color: AppColors.ui03,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No terms match "$searchQuery"',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, i) {
                    final term = filteredDeck[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Dismissible(
                        key: ValueKey(term.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) =>
                            ref.read(deckProvider.notifier).remove(term.id),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppColors.supportError.withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: AppColors.supportError,
                          ),
                        ),
                        child: VocabTermTile(term: term, showSaveButton: false),
                      ),
                    );
                  }, childCount: filteredDeck.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
