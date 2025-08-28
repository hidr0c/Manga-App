import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/manga.dart';
import '../models/chapter.dart';

class MangadexService {
  static const String baseUrl = 'https://api.mangadex.org';
  static const String coversUrl = 'https://uploads.mangadex.org/covers';

  Future<List<Manga>> searchManga({
    String? query,
    List<String>? genres,
    String? status,
    int limit = 20,
    int offset = 0,
  }) async {
    final Map<String, String> params = {};

    if (query != null && query.isNotEmpty) {
      params['title'] = query;
    }

    if (genres != null && genres.isNotEmpty) {
      params['includedTags[]'] = genres.join(',');
    }

    if (status != null && status.isNotEmpty) {
      params['status[]'] = status;
    }

    params['limit'] = limit.toString();
    params['offset'] = offset.toString();
    params['includes[]'] = [
      'cover_art',
      'author',
      'artist',
      'scanlation_group',
    ].join(',');

    final uri = Uri.parse('$baseUrl/manga').replace(queryParameters: params);

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final mangaList = data['data'] as List;

        return mangaList.map((json) => Manga.fromJson(json)).toList();
      } else {
        throw Exception('Failed to search manga: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<Chapter>> getMangaChapters(
    String mangaId, {
    String language = 'en',
    int limit = 50,
    int offset = 0,
  }) async {
    final params = {
      'manga': mangaId,
      'translatedLanguage[]': language,
      'limit': limit.toString(),
      'offset': offset.toString(),
      'includes[]': 'manga',
    };

    final uri = Uri.parse('$baseUrl/chapter').replace(queryParameters: params);

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final chapterList = data['data'] as List;

        return chapterList.map((json) => Chapter.fromJson(json)).toList();
      } else {
        throw Exception('Failed to get chapters: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<String>> getChapterImages(String chapterId) async {
    final uri = Uri.parse('$baseUrl/at-home/server/$chapterId');

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final baseUrl = data['baseUrl'];
        final chapter = data['chapter'];
        final images = chapter['data'] as List;

        return images
            .map((image) => '$baseUrl/data/${chapter['hash']}/$image')
            .toList();
      } else {
        throw Exception('Failed to get chapter images: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Manga> getMangaDetails(String mangaId) async {
    final params = {
      'includes[]': [
        'cover_art',
        'author',
        'artist',
        'scanlation_group',
      ].join(','),
    };

    final uri = Uri.parse(
      '$baseUrl/manga/$mangaId',
    ).replace(queryParameters: params);

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Manga.fromJson(data['data']);
      } else {
        throw Exception('Failed to get manga details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<CoverImages>> getMangaCovers(
    String mangaId, {
    int limit = 10,
  }) async {
    final params = {
      'manga[]': mangaId,
      'limit': limit.toString(),
      'order[volume]': 'asc',
    };

    final uri = Uri.parse('$baseUrl/cover').replace(queryParameters: params);

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final coversList = data['data'] as List;

        return coversList.map((json) {
          final attributes = json['attributes'];
          return CoverImages.fromJson(attributes, mangaId);
        }).toList();
      } else {
        throw Exception('Failed to get manga covers: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<CoverImages> getCoverDetails(String coverId, String mangaId) async {
    final uri = Uri.parse('$baseUrl/cover/$coverId');

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final attributes = data['data']['attributes'];
        return CoverImages.fromJson(attributes, mangaId);
      } else {
        throw Exception('Failed to get cover details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<String>> getGenres() async {
    final uri = Uri.parse('$baseUrl/manga/tag');

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final tags = data['data'] as List;

        return tags
            .where((tag) => tag['attributes']['group'] == 'genre')
            .map((tag) => tag['attributes']['name']['en'] as String)
            .toList();
      } else {
        throw Exception('Failed to get genres: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
