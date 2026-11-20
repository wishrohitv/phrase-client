import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 640;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainer,
        border: Border(
          top: BorderSide(color: AppColors.outlineVariant, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: isWide
          ? Row(
            spacing: 8.0,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [_brand(), Expanded(child: _links()), _copyright()],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _brand(),
                const SizedBox(height: 16),
                _links(),
                const SizedBox(height: 12),
                _copyright(),
              ],
            ),
    );
  }

  Widget _brand() => const Text(
    'Phrase',
    style: TextStyle(
      fontFamily: 'IBM Plex Sans',
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
  );

  Widget _links() => Wrap(
    spacing: 24,
    runSpacing: 8,
    children: const [
      _FooterLink('Progress Tracking'),
      _FooterLink('Vocabulary Deck'),
      _FooterLink('Privacy Policy'),
      _FooterLink('Terms of Service'),
    ],
  );

  Widget _copyright() => Flexible(
    child: const Text(
      '© 2026 Phrase. Learn from what you watch.',
      style: TextStyle(
        fontFamily: 'IBM Plex Sans',
        fontSize: 12,
        color: AppColors.secondary,
      ),
    ),
  );
}

class _FooterLink extends StatelessWidget {
  final String label;
  const _FooterLink(this.label);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'IBM Plex Sans',
          fontSize: 12,
          color: AppColors.secondary,
        ),
      ),
    );
  }
}
