import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/article.dart';
import '../../providers/bookmarks_provider.dart';
import '../../providers/articles_provider.dart';

class ArticleDetailScreen extends StatefulWidget {
  final Article article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  late Article _article;

  @override
  void initState() {
    super.initState();
    _article = widget.article;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(),
          _buildArticleContent(),
        ],
      ),
    );
  }

  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.background,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black45,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(LucideIcons.chevronLeft,
              color: Colors.white, size: 20),
        ),
      ),
      actions: [
        // Share button
        GestureDetector(
          onTap: () {
            if (_article.sourceUrl != null) {
              Clipboard.setData(ClipboardData(text: _article.sourceUrl!));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Link copied!',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: Colors.white)),
                  backgroundColor: AppColors.surface,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              );
            }
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(LucideIcons.share2,
                color: Colors.white, size: 18),
          ),
        ),

        // Bookmark button
        Consumer<BookmarksProvider>(
          builder: (context, bookmarks, _) {
            final saved = bookmarks.isBookmarked(_article.id);
            return GestureDetector(
              onTap: () async {
                final articlesProvider = context.read<ArticlesProvider>();
                final newStatus = await bookmarks.toggleBookmark(_article);
                articlesProvider.updateBookmarkStatus(_article.id, newStatus);
                setState(() {
                  _article = _article.copyWith(isBookmarked: newStatus);
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: saved
                      ? AppColors.primary.withOpacity(0.9)
                      : Colors.black45,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  saved ? LucideIcons.bookMarked : LucideIcons.bookmark,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Hero image
            _article.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: _article.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.surfaceElevated,
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.surfaceElevated,
                      child: const Icon(LucideIcons.image,
                          color: AppColors.textMuted, size: 50),
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: AppColors.primaryGradient,
                      ),
                    ),
                    child: const Icon(LucideIcons.newspaper,
                        color: Colors.white30, size: 80),
                  ),

            // Gradient overlay
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.background],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticleContent() {
    final categoryColor =
        AppColors.categoryColors[_article.category] ?? AppColors.primary;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category & Meta row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: categoryColor.withOpacity(0.3), width: 1),
                  ),
                  child: Text(
                    (_article.category ?? 'News').toUpperCase(),
                    style: AppTextStyles.categoryTag
                        .copyWith(color: categoryColor),
                  ),
                ),
                const Spacer(),
                Text(
                  timeago.format(_article.publishedAt),
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              _article.title,
              style: AppTextStyles.displayMedium,
            ),
            const SizedBox(height: 16),

            // Author & Source info
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primary.withOpacity(0.2),
                    child: const Icon(LucideIcons.user,
                        size: 16, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _article.author ?? 'Staff Reporter',
                          style: AppTextStyles.labelLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          _article.sourceName ?? 'Unknown Source',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppColors.primary.withOpacity(0.2),
                          width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.clock,
                            size: 11, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          '5 min read',
                          style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            const Divider(color: AppColors.border),
            const SizedBox(height: 20),

            // Description
            if (_article.description != null) ...[
              Text(
                _article.description!,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Content
            if (_article.content != null) ...[
              Text(
                _article.content!
                    .replaceAll(RegExp(r'\[\+\d+ chars\]'), '')
                    .trim(),
                style: AppTextStyles.bodyLarge,
              ),
              const SizedBox(height: 24),
            ],

            // Read full article CTA
            if (_article.sourceUrl != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.1),
                      AppColors.accent.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.2), width: 1),
                ),
                child: Column(
                  children: [
                    Text(
                      'Want to read the full story?',
                      style: AppTextStyles.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Visit the original source for the complete article',
                      style: AppTextStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                              ClipboardData(text: _article.sourceUrl!));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Link copied to clipboard!',
                                  style: AppTextStyles.bodyMedium
                                      .copyWith(color: Colors.white)),
                              backgroundColor: AppColors.surface,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        },
                        icon: const Icon(LucideIcons.externalLink, size: 16),
                        label: const Text('Copy Source Link'),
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
