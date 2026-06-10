import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../services/news_service.dart';

class SearchProvider extends ChangeNotifier {
  final NewsService _newsService = NewsService();

  List<Article> _results = [];
  String _query = '';
  bool _isLoading = false;
  bool _hasSearched = false;

  List<Article> get results => _results;
  String get query => _query;
  bool get isLoading => _isLoading;
  bool get hasSearched => _hasSearched;

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _results = [];
      _query = '';
      _hasSearched = false;
      notifyListeners();
      return;
    }

    _query = query;
    _isLoading = true;
    _hasSearched = true;
    notifyListeners();

    try {
      _results = await _newsService.searchArticles(query: query);
    } catch (e) {
      _results = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _results = [];
    _query = '';
    _hasSearched = false;
    _isLoading = false;
    notifyListeners();
  }
}
