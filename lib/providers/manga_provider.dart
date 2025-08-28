import 'package:flutter/foundation.dart';
import '../models/manga.dart';
import '../models/chapter.dart';
import '../services/mangadex_service.dart';
import '../services/local_storage_service.dart';

class MangaProvider with ChangeNotifier {
  final MangadexService _mangadexService = MangadexService();
  final LocalStorageService _localStorageService = LocalStorageService();

  List<Manga> _mangaList = [];
  List<Manga> _favorites = [];
  List<String> _genres = [];
  bool _isLoading = false;
  String? _error;

  List<Manga> get mangaList => _mangaList;
  List<Manga> get favorites => _favorites;
  List<String> get genres => _genres;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> searchManga({
    String? query,
    List<String>? selectedGenres,
    String? status,
    bool loadMore = false,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final offset = loadMore ? _mangaList.length : 0;
      final results = await _mangadexService.searchManga(
        query: query,
        genres: selectedGenres,
        status: status,
        offset: offset,
      );

      if (loadMore) {
        _mangaList.addAll(results);
      } else {
        _mangaList = results;
      }

      // Check favorites for each manga
      for (var manga in _mangaList) {
        manga = manga.copyWith(
          isFavorite: await _localStorageService.isFavorite(manga.id),
        );
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFavorites() async {
    try {
      _favorites = await _localStorageService.getFavorites();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(Manga manga) async {
    try {
      await _localStorageService.toggleFavorite(manga);

      // Update the manga in the list
      final index = _mangaList.indexWhere((m) => m.id == manga.id);
      if (index != -1) {
        _mangaList[index] = manga.copyWith(isFavorite: !manga.isFavorite);
      }

      // Reload favorites
      await loadFavorites();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<List<CoverImages>> getMangaCovers(String mangaId) async {
    try {
      return await _mangadexService.getMangaCovers(mangaId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<CoverImages> getCoverDetails(String coverId, String mangaId) async {
    try {
      return await _mangadexService.getCoverDetails(coverId, mangaId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return CoverImages();
    }
  }

  Future<List<Chapter>> getMangaChapters(String mangaId) async {
    try {
      final chapters = await _mangadexService.getMangaChapters(mangaId);

      // Check which chapters are read
      for (var chapter in chapters) {
        chapter = chapter.copyWith(
          isRead: await _localStorageService.isChapterRead(chapter.id),
        );
      }

      return chapters;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<List<String>> getChapterImages(String chapterId) async {
    try {
      return await _mangadexService.getChapterImages(chapterId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<void> toggleChapterRead(String chapterId) async {
    try {
      await _localStorageService.toggleChapterRead(chapterId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadGenres() async {
    try {
      _genres = await _mangadexService.getGenres();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<List<String>> getMangaGenres({bool forceRefresh = false}) async {
    try {
      if (!forceRefresh && _genres.isNotEmpty) {
        return _genres;
      }
      return await _mangadexService.getGenres();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<void> refreshGenres() async {
    try {
      _genres = await _mangadexService.getGenres();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
