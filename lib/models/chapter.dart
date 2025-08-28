class Chapter {
  final String id;
  final String mangaId;
  final String title;
  final String? chapter;
  final String? volume;
  final List<String> pages;
  final String language;
  final DateTime? publishAt;
  final bool isRead;

  Chapter({
    required this.id,
    required this.mangaId,
    required this.title,
    this.chapter,
    this.volume,
    required this.pages,
    required this.language,
    this.publishAt,
    this.isRead = false,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    final attributes = json['attributes'] ?? {};
    final relationships = json['relationships'] ?? [];

    // Find manga relationship
    String mangaId = '';
    for (var relationship in relationships) {
      if (relationship['type'] == 'manga') {
        mangaId = relationship['id'];
        break;
      }
    }

    return Chapter(
      id: json['id'] ?? '',
      mangaId: mangaId,
      title: attributes['title'] ?? '',
      chapter: attributes['chapter'],
      volume: attributes['volume'],
      pages: [], // Will be populated when fetching chapter images
      language: attributes['translatedLanguage'] ?? 'en',
      publishAt: attributes['publishAt'] != null
          ? DateTime.parse(attributes['publishAt'])
          : null,
    );
  }

  Chapter copyWith({
    String? id,
    String? mangaId,
    String? title,
    String? chapter,
    String? volume,
    List<String>? pages,
    String? language,
    DateTime? publishAt,
    bool? isRead,
  }) {
    return Chapter(
      id: id ?? this.id,
      mangaId: mangaId ?? this.mangaId,
      title: title ?? this.title,
      chapter: chapter ?? this.chapter,
      volume: volume ?? this.volume,
      pages: pages ?? this.pages,
      language: language ?? this.language,
      publishAt: publishAt ?? this.publishAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mangaId': mangaId,
      'title': title,
      'chapter': chapter,
      'volume': volume,
      'pages': pages,
      'language': language,
      'publishAt': publishAt?.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory Chapter.fromLocalJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'],
      mangaId: json['mangaId'],
      title: json['title'],
      chapter: json['chapter'],
      volume: json['volume'],
      pages: List<String>.from(json['pages'] ?? []),
      language: json['language'],
      publishAt: json['publishAt'] != null
          ? DateTime.parse(json['publishAt'])
          : null,
      isRead: json['isRead'] ?? false,
    );
  }

  String get displayTitle {
    if (title.isNotEmpty) {
      return title;
    } else if (chapter != null) {
      return 'Chapter $chapter';
    } else {
      return 'Chapter';
    }
  }
}
