class CoverImages {
  final String? original;
  final String? thumbnail;
  final String? small;
  final String? medium;
  final String? large;
  final String? extraLarge;
  final String? coverId;
  final String? volume;
  final String? description;

  CoverImages({
    this.original,
    this.thumbnail,
    this.small,
    this.medium,
    this.large,
    this.extraLarge,
    this.coverId,
    this.volume,
    this.description,
  });

  factory CoverImages.fromJson(Map<String, dynamic> json, String mangaId) {
    final fileName = json['fileName'];
    final baseUrl = 'https://uploads.mangadex.org/covers/$mangaId';

    return CoverImages(
      original: fileName != null ? '$baseUrl/$fileName' : null,
      thumbnail: fileName != null ? '$baseUrl/$fileName.256.jpg' : null,
      small: fileName != null ? '$baseUrl/$fileName.512.jpg' : null,
      medium: fileName != null ? '$baseUrl/$fileName' : null,
      large: fileName != null ? '$baseUrl/$fileName' : null,
      extraLarge: fileName != null ? '$baseUrl/$fileName' : null,
      coverId: json['id'],
      volume: json['volume'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'original': original,
      'thumbnail': thumbnail,
      'small': small,
      'medium': medium,
      'large': large,
      'extraLarge': extraLarge,
      'coverId': coverId,
      'volume': volume,
      'description': description,
    };
  }

  factory CoverImages.fromLocalJson(Map<String, dynamic> json) {
    return CoverImages(
      original: json['original'],
      thumbnail: json['thumbnail'],
      small: json['small'],
      medium: json['medium'],
      large: json['large'],
      extraLarge: json['extraLarge'],
      coverId: json['coverId'],
      volume: json['volume'],
      description: json['description'],
    );
  }

  // Helper method to get the best available image URL
  String? get bestUrl =>
      extraLarge ?? large ?? medium ?? small ?? thumbnail ?? original;

  // Helper method to get thumbnail URL (prioritize small sizes for performance)
  String? get thumbnailUrl => thumbnail ?? small ?? original;
}

class Manga {
  final String id;
  final String title;
  final String? description;
  final CoverImages coverImages;
  final List<String> authors;
  final List<String> artists;
  final List<String> genres;
  final String status;
  final double? rating;
  final int? year;
  final bool isFavorite;

  Manga({
    required this.id,
    required this.title,
    this.description,
    required this.coverImages,
    required this.authors,
    required this.artists,
    required this.genres,
    required this.status,
    this.rating,
    this.year,
    this.isFavorite = false,
  });

  factory Manga.fromJson(Map<String, dynamic> json) {
    final attributes = json['attributes'] ?? {};
    final relationships = json['relationships'] ?? [];

    // Extract cover images
    CoverImages coverImages = CoverImages();
    for (var relationship in relationships) {
      if (relationship['type'] == 'cover_art') {
        final coverAttributes = relationship['attributes'];
        if (coverAttributes != null) {
          coverImages = CoverImages.fromJson(coverAttributes, json['id']);
        }
      }
    }

    // Extract authors and artists
    final authors = <String>[];
    final artists = <String>[];
    for (var relationship in relationships) {
      if (relationship['type'] == 'author') {
        final authorAttributes = relationship['attributes'];
        if (authorAttributes != null && authorAttributes['name'] != null) {
          authors.add(authorAttributes['name']);
        }
      } else if (relationship['type'] == 'artist') {
        final artistAttributes = relationship['attributes'];
        if (artistAttributes != null && artistAttributes['name'] != null) {
          artists.add(artistAttributes['name']);
        }
      }
    }

    // Extract genres/tags
    final genres = <String>[];
    final tags = attributes['tags'] ?? [];
    for (var tag in tags) {
      final tagAttributes = tag['attributes'];
      if (tagAttributes != null && tagAttributes['name'] != null) {
        final name = tagAttributes['name'];
        if (name['en'] != null) {
          genres.add(name['en']);
        }
      }
    }

    return Manga(
      id: json['id'] ?? '',
      title: attributes['title']?['en'] ?? 'Unknown Title',
      description: attributes['description']?['en'],
      coverImages: coverImages,
      authors: authors,
      artists: artists,
      genres: genres,
      status: attributes['status'] ?? 'unknown',
      rating: attributes['rating']?['average'],
      year: attributes['year'],
    );
  }

  Manga copyWith({
    String? id,
    String? title,
    String? description,
    CoverImages? coverImages,
    List<String>? authors,
    List<String>? artists,
    List<String>? genres,
    String? status,
    double? rating,
    int? year,
    bool? isFavorite,
  }) {
    return Manga(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      coverImages: coverImages ?? this.coverImages,
      authors: authors ?? this.authors,
      artists: artists ?? this.artists,
      genres: genres ?? this.genres,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      year: year ?? this.year,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'coverImages': coverImages.toJson(),
      'authors': authors,
      'artists': artists,
      'genres': genres,
      'status': status,
      'rating': rating,
      'year': year,
      'isFavorite': isFavorite,
    };
  }

  factory Manga.fromLocalJson(Map<String, dynamic> json) {
    return Manga(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      coverImages: json['coverImages'] != null
          ? CoverImages.fromLocalJson(json['coverImages'])
          : CoverImages(),
      authors: List<String>.from(json['authors'] ?? []),
      artists: List<String>.from(json['artists'] ?? []),
      genres: List<String>.from(json['genres'] ?? []),
      status: json['status'],
      rating: json['rating'],
      year: json['year'],
      isFavorite: json['isFavorite'] ?? false,
    );
  }
}
