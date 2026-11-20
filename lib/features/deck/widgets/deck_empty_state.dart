import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class DeckEmptyState extends StatelessWidget {
  const DeckEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.ui02,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.library_books_outlined,
                size: 32,
                color: AppColors.ui04,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Your deck is empty',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Discover films and save vocabulary terms by tapping the bookmark icon.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textHelper,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
