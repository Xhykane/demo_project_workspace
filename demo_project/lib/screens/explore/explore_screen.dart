import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/article.dart';
import '../../providers/search_provider.dart';
import '../article_detail/article_detail_screen.dart';
import 'package:timeago/timeago.dart' as timeago;

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isFocused = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildSearchBar(),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Explore', style: AppTextStyles.displayMedium),
          const SizedBox(height: 4),
          Text(
            'Discover stories from around the world',
            style: AppTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _isFocused ? AppColors.primary : AppColors.border,
            width: _isFocused ? 1.5 : 1,
          ),
          boxShadow: _isFocused
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.15),
                    blurRadius: 12,
                    spreadRadius: 0,
                  )
                ]
              : null,
        ),
        child: Focus(
          onFocusChange: (focused) => setState(() => _isFocused = focused),
          child: TextField(
            controller: _searchController,
            style: AppTextStyles.bodyLarge
                .copyWith(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search news, topics, sources...',
              hintStyle:
                  AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
              prefixIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(LucideIcons.search,
                    color: AppColors.textMuted, size: 20),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        context.read<SearchProvider>().clearSearch();
                      },
                      icon: const Icon(LucideIcons.x,
                          color: AppColors.textMuted, size: 18),
                    )
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
            onChanged: (value) {
              setState(() {});
              if (value.length > 2) {
                context.read<SearchProvider>().search(value);
              } else if (value.isEmpty) {
                context.read<SearchProvider>().clearSearch();
              }
            },
            onSubmitted: (value) {
              context.read<SearchProvider>().search(value);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Consumer<SearchProvider>(
      builder: (context, searchProvider, _) {
        if (!searchProvider.hasSearched) {
          return _buildTrendingTopics();
        }
        if (searchProvider.isLoading) {
          return _buildSearchShimmer();
        }
        if (searchProvider.results.isEmpty) {
          return _buildEmptyState();
        }
        return _buildSearchResults(searchProvider.results);
      },
    );
  }

  Widget _buildTrendingTopics() {
    final topics = [
      ('🤖 Artificial Intelligence', 'AI & Machine Learning'),
      ('💰 Business & Finance', 'Markets & Economy'),
      ('🌍 World Affairs', 'Global Politics'),
      ('🔬 Science & Discovery', 'Research & Innovation'),
      ('⚽ Sports', 'Results & Analysis'),
      ('🎬 Entertainment', 'Movies, Music & Culture'),
      ('🏥 Health & Wellness', 'Medical News'),
      ('🚀 Technology', 'Tech & Startups'),
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Trending Topics', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 16),
          ...topics.map((topic) => _buildTopicCard(topic.$1, topic.$2)),
        ],
      ),
    );
  }

  Widget _buildTopicCard(String emoji, String label) {
    return GestureDetector(
      onTap: () {
        _searchController.text = label;
        context.read<SearchProvider>().search(label);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: AppTextStyles.headlineSmall),
            ),
            const Icon(LucideIcons.chevronRight,
                color: AppColors.textMuted, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults(List<Article> results) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      itemCount: results.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '${results.length} results',
              style: AppTextStyles.bodyMedium,
            ),
          );
        }
        final article = results[index - 1];
        return _buildSearchResultCard(article);
      },
    );
  }

  Widget _buildSearchResultCard(Article article) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ArticleDetailScreen(article: article),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (article.imageUrl != null)
              CachedNetworkImage(
                imageUrl: article.imageUrl!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 160,
                  color: AppColors.surfaceElevated,
                ),
                errorWidget: (context, url, error) => Container(
                  height: 80,
                  color: AppColors.surfaceElevated,
                  child: const Icon(LucideIcons.image,
                      color: AppColors.textMuted),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: AppTextStyles.headlineSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (article.description != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      article.description!,
                      style: AppTextStyles.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        article.sourceName ?? 'Unknown',
                        style: AppTextStyles.bodySmall,
                      ),
                      const Spacer(),
                      Text(
                        timeago.format(article.publishedAt),
                        style: AppTextStyles.bodySmall,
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                LucideIcons.searchX,
                color: AppColors.textMuted,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            Text('No results found', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Try different keywords or check your spelling',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchShimmer() {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceElevated,
      highlightColor: AppColors.border,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        itemCount: 4,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 200,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
