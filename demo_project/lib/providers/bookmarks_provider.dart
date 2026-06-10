import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/article.dart';

class BookmarksProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Article> _bookmarks = [];
  bool _isLoading = false;
  String? _error;

  List<Article> get bookmarks => _bookmarks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool isBookmarked(String articleId) {
    return _bookmarks.any((a) => a.id == articleId);
  }

  Future<void> loadBookmarks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        _bookmarks = [];
        _isLoading = false;
        notifyListeners();
        return;
      }

      final data = await _supabase
          .from('bookmarks')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      _bookmarks = (data as List).map((e) {
        final articleData = e['article_data'];
        if (articleData != null) {
          return Article.fromSupabaseJson(
              Map<String, dynamic>.from(articleData));
        }
        return Article(
          id: e['article_id'] ?? '',
          title: e['article_title'] ?? 'Unknown Article',
          publishedAt: DateTime.now(),
          isBookmarked: true,
        );
      }).toList();
    } catch (e) {
      _error = 'Failed to load bookmarks';
      _bookmarks = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleBookmark(Article article) async {
    final alreadyBookmarked = isBookmarked(article.id);

    // Optimistic update
    if (alreadyBookmarked) {
      _bookmarks.removeWhere((a) => a.id == article.id);
    } else {
      _bookmarks.insert(0, article.copyWith(isBookmarked: true));
    }
    notifyListeners();

    try {
      final userId = _supabase.auth.currentUser?.id;

      if (userId == null) {
        // Store locally without user auth (guest mode)
        return !alreadyBookmarked;
      }

      if (alreadyBookmarked) {
        await _supabase
            .from('bookmarks')
            .delete()
            .eq('user_id', userId)
            .eq('article_id', article.id);
      } else {
        await _supabase.from('bookmarks').insert({
          'user_id': userId,
          'article_id': article.id,
          'article_title': article.title,
          'article_data': article.toJson(),
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      return !alreadyBookmarked;
    } catch (e) {
      // Revert optimistic update on error
      if (alreadyBookmarked) {
        _bookmarks.insert(0, article.copyWith(isBookmarked: true));
      } else {
        _bookmarks.removeWhere((a) => a.id == article.id);
      }
      notifyListeners();
      return alreadyBookmarked;
    }
  }

  void addLocalBookmark(Article article) {
    if (!isBookmarked(article.id)) {
      _bookmarks.insert(0, article.copyWith(isBookmarked: true));
      notifyListeners();
    }
  }

  void removeLocalBookmark(String articleId) {
    _bookmarks.removeWhere((a) => a.id == articleId);
    notifyListeners();
  }
}
