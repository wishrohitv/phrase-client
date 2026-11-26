import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/models/scene.dart';
import '../../core/theme/app_colors.dart';

class SceneStillCard extends StatelessWidget {
  final Scene scene;
  const SceneStillCard({super.key, required this.scene});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.ui01,
        borderRadius: BorderRadius.circular(2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Still image
          if (scene.stillImageUrl != null)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: CachedNetworkImage(
                imageUrl: scene.stillImageUrl ?? '',
                fit: BoxFit.cover,
                placeholder: (ctx, val) => Shimmer.fromColors(
                  baseColor: AppColors.ui02,
                  highlightColor: AppColors.ui03,
                  child: Container(color: AppColors.ui02),
                ),
                errorBuilder: (ctx, url, err) => Container(
                  color: AppColors.ui02,
                  child: const Icon(
                    Icons.image_outlined,
                    color: AppColors.ui04,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Timestamp + setting
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 12,
                      color: AppColors.ui05,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      scene.timestamp,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (scene.setting != null) ...[
                      const SizedBox(width: 8),
                      const Text('·', style: TextStyle(color: AppColors.ui04)),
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
                const SizedBox(height: 8),
                // Dialogue quote
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.ui02,
                    borderRadius: BorderRadius.circular(2),
                    border: Border(
                      left: BorderSide(color: AppColors.primary, width: 3),
                    ),
                  ),
                  child: Text(
                    scene.dialogue,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
