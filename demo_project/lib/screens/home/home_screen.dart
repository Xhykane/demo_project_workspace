import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/article.dart';
import '../../providers/articles_provider.dart';
import '../../providers/bookmarks_provider.dart';
import '../article_detail/article_detail_screen.dart';
import 'widgets/category_chip.dart';
import 'widgets/featured_article_card.dart';
import 'widgets/article_list_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ArticlesProvider>().loadFeed();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(),
          _buildCategoryChips(),
          _buildFeaturedSection(),
          _buildSectionHeader('Latest News'),
          _buildArticlesList(),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: AppColors.background,
      expandedHeight: 80,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppColors.primaryGradient,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                LucideIcons.newspaper,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'DemoProject',
              style: AppTextStyles.headlineMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(LucideIcons.bell, size: 20),
          color: AppColors.textSecondary,
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary.withOpacity(0.2),
            child: const Icon(
              LucideIcons.user,
              size: 16,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChips() {
    return SliverToBoxAdapter(
      child: Consumer<ArticlesProvider>(
        builder: (context, provider, _) {
          return SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: provider.categories.length,
              itemBuilder: (context, index) {
                final category = provider.categories[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: CategoryChip(
                    label: _capitalize(category),
                    isSelected: provider.selectedCategory == category,
                    onTap: () => provider.loadCategoryArticles(category),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedSection() {
    return SliverToBoxAdapter(
      child: Consumer<ArticlesProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return _buildFeaturedShimmer();
          }
          if (provider.featuredArticles.isEmpty) {
            return const SizedBox.shrink();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Text('Featured', style: AppTextStyles.headlineMedium),
              ),
              SizedBox(
                height: 280,
                child: PageView.builder(
                  controller: PageController(viewportFraction: 0.88),
                  itemCount: provider.featuredArticles.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: FeaturedArticleCard(
                        article: provider.featuredArticles[index],
                        onTap: () => _navigateToDetail(
                            provider.featuredArticles[index]),
                        onBookmark: () => _toggleBookmark(
                            provider.featuredArticles[index]),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTextStyles.headlineMedium),
            Text(
              'See all',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticlesList() {
    return Consumer<ArticlesProvider>(
      builder: (context, provider, _) {
        final articles = provider.currentCategoryArticles.isEmpty
            ? provider.articles
            : provider.currentCategoryArticles;

        if (provider.isLoading) {
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildArticleShimmer(),
              childCount: 5,
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final article = articles[index];
              return ArticleListTile(
                article: article,
                onTap: () => _navigateToDetail(article),
                onBookmark: () => _toggleBookmark(article),
              );
            },
            childCount: articles.length,
          ),
        );
      },
    );
  }

  void _navigateToDetail(Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ArticleDetailScreen(article: article),
      ),
    );
  }

  Future<void> _toggleBookmark(Article article) async {
    final bookmarksProvider = context.read<BookmarksProvider>();
    final articlesProvider = context.read<ArticlesProvider>();
    final newStatus = await bookmarksProvider.toggleBookmark(article);
    articlesProvider.updateBookmarkStatus(article.id, newStatus);
  }

  Widget _buildFeaturedShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Shimmer.fromColors(
          baseColor: AppColors.surfaceElevated,
          highlightColor: AppColors.border,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 280,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildArticleShimmer() {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceElevated,
      highlightColor: AppColors.border,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Row(
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                      )),
                  const SizedBox(height: 8),
                  Container(
                      height: 14,
                      width: 200,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                      )),
                  const SizedBox(height: 8),
                  Container(
                      height: 12,
                      width: 100,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : s;
}
