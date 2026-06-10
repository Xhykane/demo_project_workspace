import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/article.dart';
import '../../../providers/bookmarks_provider.dart';

class ArticleListTile extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  const ArticleListTile({
    super.key,
    required this.article,
    required this.onTap,
    required this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 90,
                height: 90,
                child: article.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: article.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.surfaceElevated,
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.surfaceElevated,
                          child: const Icon(LucideIcons.image,
                              color: AppColors.textMuted, size: 24),
                        ),
                      )
                    : Container(
                        color: AppColors.surfaceElevated,
                        child: const Icon(LucideIcons.newspaper,
                            color: AppColors.textMuted),
                      ),
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category tag
                  if (article.category != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: (AppColors.categoryColors[article.category] ??
                                AppColors.primary)
                            .withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        (article.category ?? '').toUpperCase(),
                        style: AppTextStyles.categoryTag.copyWith(
                          color:
                              AppColors.categoryColors[article.category] ??
                                  AppColors.primary,
                        ),
                      ),
                    ),

                  // Title
                  Text(
                    article.title,
                    style: AppTextStyles.headlineSmall.copyWith(fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Meta
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          article.sourceName ?? 'Unknown',
                          style: AppTextStyles.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '• ${timeago.format(article.publishedAt)}',
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(width: 8),
                      Consumer<BookmarksProvider>(
                        builder: (context, bookmarks, _) {
                          final saved = bookmarks.isBookmarked(article.id);
                          return GestureDetector(
                            onTap: onBookmark,
                            child: Icon(
                              saved
                                  ? LucideIcons.bookMarked
                                  : LucideIcons.bookmark,
                              size: 16,
                              color: saved
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                          );
                        },
                      ),
                    ],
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
