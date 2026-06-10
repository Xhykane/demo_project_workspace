import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/article.dart';

class NewsService {
  static const String _baseUrl = 'https://newsapi.org/v2';
  final _supabase = Supabase.instance.client;

  String get _apiKey => dotenv.env['NEWS_API_KEY'] ?? '';

  // Categories available
  static const List<String> categories = [
    'general',
    'technology',
    'business',
    'sports',
    'entertainment',
    'health',
    'science',
  ];

  Future<List<Article>> getTopHeadlines({
    String category = 'general',
    String country = 'us',
    int pageSize = 20,
    int page = 1,
  }) async {
    List<Article> articles = [];

    // 1. Fetch from Supabase (Publisher articles)
    try {
      var query = _supabase.from('articles').select('*');
      
      if (category != 'general') {
        query = query.eq('category', category);
      }
      
      final supabaseData = await query
          .order('published_at', ascending: false)
          .limit(pageSize);
          
      articles.addAll(supabaseData.map((e) => Article.fromSupabaseJson(e)));
    } catch (e) {
      print('Supabase fetch error: $e');
    }

    // 2. Fetch from NewsAPI
    if (articles.length < pageSize && _apiKey.isNotEmpty && _apiKey != 'your-newsapi-key') {
      final uri = Uri.parse('$_baseUrl/top-headlines').replace(queryParameters: {
        'category': category,
        'country': country,
        'pageSize': (pageSize - articles.length).toString(),
        'page': page.toString(),
        'apiKey': _apiKey,
      });

      try {
        final response = await http.get(uri);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final List newsApiArticles = data['articles'] ?? [];
          articles.addAll(newsApiArticles
              .map((e) => Article.fromNewsApiJson(e))
              .where((a) => a.title != '[Removed]' && a.imageUrl != null));
        }
      } catch (e) {
        print('NewsAPI fetch error: $e');
      }
    }

    if (articles.isEmpty) {
      return _getFallbackArticles(category);
    }
    
    // Sort by date descending
    articles.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return articles;
  }

  Future<List<Article>> searchArticles({
    required String query,
    int pageSize = 20,
    int page = 1,
  }) async {
    if (query.isEmpty) return [];
    List<Article> articles = [];

    // 1. Search in Supabase
    try {
      final supabaseData = await _supabase
          .from('articles')
          .select('*')
          .or('title.ilike.%$query%,description.ilike.%$query%,content.ilike.%$query%')
          .order('published_at', ascending: false)
          .limit(pageSize);
          
      articles.addAll(supabaseData.map((e) => Article.fromSupabaseJson(e)));
    } catch (e) {
      print('Supabase search error: $e');
    }

    // 2. Search in NewsAPI
    if (articles.length < pageSize && _apiKey.isNotEmpty && _apiKey != 'your-newsapi-key') {
      final uri = Uri.parse('$_baseUrl/everything').replace(queryParameters: {
        'q': query,
        'language': 'en',
        'sortBy': 'relevancy',
        'pageSize': (pageSize - articles.length).toString(),
        'page': page.toString(),
        'apiKey': _apiKey,
      });

      try {
        final response = await http.get(uri);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final List newsApiArticles = data['articles'] ?? [];
          articles.addAll(newsApiArticles
              .map((e) => Article.fromNewsApiJson(e))
              .where((a) => a.title != '[Removed]' && a.imageUrl != null));
        }
      } catch (e) {
        print('NewsAPI search error: $e');
      }
    }

    return articles;
  }

  List<Article> _getFallbackArticles(String category) {
    // Fallback mock articles when API is unavailable
    return [
      Article(
        id: '1',
        title: 'Breaking: The Future of Technology in 2026',
        description:
            'Experts predict major breakthroughs in AI, quantum computing, and sustainable energy. A deep dive into what the next decade holds for humanity.',
        imageUrl:
            'https://images.unsplash.com/photo-1518770660439-4636190af475?w=800',
        category: category,
        author: 'Sarah Johnson',
        sourceName: 'Tech Insider',
        publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Article(
        id: '2',
        title: 'Global Markets Rally as Inflation Data Shows Improvement',
        description:
            'Stock markets around the world posted strong gains today after new data indicated that inflation pressures may be easing faster than expected.',
        imageUrl:
            'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800',
        category: category,
        author: 'Michael Chen',
        sourceName: 'Financial Times',
        publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      Article(
        id: '3',
        title: 'Scientists Discover New Species in the Amazon Rainforest',
        description:
            'An international team of researchers has documented 47 new species during a six-month expedition in an unexplored region of the Amazon basin.',
        imageUrl:
            'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?w=800',
        category: category,
        author: 'Dr. Elena Vasquez',
        sourceName: 'Nature Journal',
        publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
      ),
      Article(
        id: '4',
        title: 'New Electric Vehicle Sets Record for Range on Single Charge',
        description:
            'A Silicon Valley startup unveiled its latest EV prototype that achieved an unprecedented 700 miles on a single charge during controlled testing.',
        imageUrl:
            'https://images.unsplash.com/photo-1571127236794-81c0bbfe1ce3?w=800',
        category: category,
        author: 'Alex Rodriguez',
        sourceName: 'EV World',
        publishedAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
      Article(
        id: '5',
        title: 'Historic Peace Agreement Signed in Middle East',
        description:
            'After years of diplomatic negotiations, two major regional powers signed a comprehensive peace agreement that analysts are calling a watershed moment.',
        imageUrl:
            'https://images.unsplash.com/photo-1529107386315-e1a2ed48a620?w=800',
        category: category,
        author: 'James Wilson',
        sourceName: 'World News Network',
        publishedAt: DateTime.now().subtract(const Duration(hours: 18)),
      ),
    ];
  }
}
