import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../services/news_service.dart';

class ArticlesProvider extends ChangeNotifier {
  final NewsService _newsService = NewsService();

  List<Article> _articles = [];
  List<Article> _featuredArticles = [];
  Map<String, List<Article>> _categoryArticles = {};
  String _selectedCategory = 'general';
  bool _isLoading = false;
  String? _error;

  List<Article> get articles => _articles;
  List<Article> get featuredArticles => _featuredArticles;
  Map<String, List<Article>> get categoryArticles => _categoryArticles;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final List<String> categories = NewsService.categories;

  Future<void> loadFeed() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load general articles
      final general = await _newsService.getTopHeadlines(
        category: 'general',
        pageSize: 20,
      );

      _articles = general;
      _featuredArticles = general.take(5).toList();

      // Load tech articles for variety
      final tech = await _newsService.getTopHeadlines(
        category: 'technology',
        pageSize: 10,
      );
      _categoryArticles['technology'] = tech;
      _categoryArticles['general'] = general;
    } catch (e) {
      _error = 'Failed to load news feed';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategoryArticles(String category) async {
    if (_categoryArticles.containsKey(category)) {
      _selectedCategory = category;
      notifyListeners();
      return;
    }

    _selectedCategory = category;
    notifyListeners();

    try {
      final articles = await _newsService.getTopHeadlines(
        category: category,
        pageSize: 20,
      );
      _categoryArticles[category] = articles;
    } catch (e) {
      _categoryArticles[category] = [];
    }
    notifyListeners();
  }

  List<Article> get currentCategoryArticles {
    return _categoryArticles[_selectedCategory] ?? [];
  }

  void updateBookmarkStatus(String articleId, bool isBookmarked) {
    for (int i = 0; i < _articles.length; i++) {
      if (_articles[i].id == articleId) {
        _articles[i] = _articles[i].copyWith(isBookmarked: isBookmarked);
      }
    }
    for (int i = 0; i < _featuredArticles.length; i++) {
      if (_featuredArticles[i].id == articleId) {
        _featuredArticles[i] =
            _featuredArticles[i].copyWith(isBookmarked: isBookmarked);
      }
    }
    _categoryArticles.forEach((key, list) {
      for (int i = 0; i < list.length; i++) {
        if (list[i].id == articleId) {
          list[i] = list[i].copyWith(isBookmarked: isBookmarked);
        }
      }
    });
    notifyListeners();
  }
}
