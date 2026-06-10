class Article {
  final String id;
  final String title;
  final String? description;
  final String? content;
  final String? imageUrl;
  final String? category;
  final String? author;
  final String? sourceName;
  final String? sourceUrl;
  final DateTime publishedAt;
  bool isBookmarked;

  Article({
    required this.id,
    required this.title,
    this.description,
    this.content,
    this.imageUrl,
    this.category,
    this.author,
    this.sourceName,
    this.sourceUrl,
    required this.publishedAt,
    this.isBookmarked = false,
  });

  factory Article.fromNewsApiJson(Map<String, dynamic> json) {
    return Article(
      id: json['url'] ?? DateTime.now().toIso8601String(),
      title: json['title'] ?? 'No Title',
      description: json['description'],
      content: json['content'],
      imageUrl: json['urlToImage'],
      category: 'general',
      author: json['author'],
      sourceName: json['source']?['name'],
      sourceUrl: json['url'],
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  factory Article.fromSupabaseJson(Map<String, dynamic> json) {
    return Article(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'No Title',
      description: json['description'],
      content: json['content'],
      imageUrl: json['image_url'],
      category: json['category'],
      author: json['author'],
      sourceName: json['source_name'],
      sourceUrl: json['source_url'],
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Article copyWith({bool? isBookmarked}) {
    return Article(
      id: id,
      title: title,
      description: description,
      content: content,
      imageUrl: imageUrl,
      category: category,
      author: author,
      sourceName: sourceName,
      sourceUrl: sourceUrl,
      publishedAt: publishedAt,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'content': content,
        'image_url': imageUrl,
        'category': category,
        'author': author,
        'source_name': sourceName,
        'source_url': sourceUrl,
        'published_at': publishedAt.toIso8601String(),
      };
}
