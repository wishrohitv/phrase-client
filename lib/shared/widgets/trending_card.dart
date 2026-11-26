import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/models/movie.dart';
import '../../core/theme/app_colors.dart';

/// Trending card — 2:3 poster with an animated overlay on hover/press.
/// The overlay reveals title, vocab tag, and CEFR level badge — exactly
/// matching the Stitch HTML design.
class TrendingCard extends StatefulWidget {
  final Movie movie;
  final VoidCallback onTap;

  const TrendingCard({super.key, required this.movie, required this.onTap});

  @override
  State<TrendingCard> createState() => _TrendingCardState();
}

class _TrendingCardState extends State<TrendingCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onEnter(_) => _ctrl.forward();
  void _onExit(_) => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: _onEnter,
      onExit: _onExit,
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => _ctrl.forward(),
        onTapUp: (_) => _ctrl.reverse(),
        onTapCancel: () => _ctrl.reverse(),
        child: ClipRect(
          child: AspectRatio(
            aspectRatio: 2 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // ── Poster ──────────────────────────────────────────────────
                _Poster(url: widget.movie.posterUrl),

                // ── Scale animation wrapper ──────────────────────────────────
                AnimatedBuilder(
                  animation: _fade,
                  builder: (context, child) => Transform.scale(
                    scale: 1.0 + (_fade.value * 0.05),
                    child: child,
                  ),
                  child: _Poster(url: widget.movie.posterUrl),
                ),

                // ── Hover overlay ────────────────────────────────────────────
                FadeTransition(
                  opacity: _fade,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          AppColors.uiBackground.withValues(alpha: 0.92),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.55],
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              widget.movie.title,
                              style: const TextStyle(
                                fontFamily: 'IBM Plex Sans',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            // Vocab tag · CEFR dot row
                            Row(
                              children: [
                                Text(
                                  widget.movie.vocabTag,
                                  style: const TextStyle(
                                    fontFamily: 'IBM Plex Sans',
                                    fontSize: 12,
                                    color: AppColors.secondary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: const BoxDecoration(
                                    color: AppColors.secondary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  widget.movie.cefrLabel,
                                  style: const TextStyle(
                                    fontFamily: 'IBM Plex Sans',
                                    fontSize: 12,
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  final String url;
  const _Poster({required this.url});

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (ctx, val) => Shimmer.fromColors(
        baseColor: AppColors.ui02,
        highlightColor: AppColors.ui03,
        child: Container(color: AppColors.ui02),
      ),
      errorBuilder: (ctx, url, err) => Container(
        color: AppColors.ui02,
        child: const Icon(Icons.movie_outlined, color: AppColors.ui04, size: 40),
      ),
    );
  }
}
