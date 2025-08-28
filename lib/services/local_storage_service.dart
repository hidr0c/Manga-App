import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/manga.dart';

class LocalStorageService {
  static const String _favoritesKey = 'favorites';
  static const String _readChaptersKey = 'read_chapters';

  Future<List<Manga>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getStringList(_favoritesKey) ?? [];

    return favoritesJson
        .map((json) => Manga.fromLocalJson(jsonDecode(json)))
        .toList();
  }

  Future<void> addToFavorites(Manga manga) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    if (!favorites.any((m) => m.id == manga.id)) {
      favorites.add(manga.copyWith(isFavorite: true));
      final favoritesJson = favorites
          .map((manga) => jsonEncode(manga.toJson()))
          .toList();
      await prefs.setStringList(_favoritesKey, favoritesJson);
    }
  }

  Future<void> removeFromFavorites(String mangaId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    favorites.removeWhere((manga) => manga.id == mangaId);
    final favoritesJson = favorites
        .map((manga) => jsonEncode(manga.toJson()))
        .toList();
    await prefs.setStringList(_favoritesKey, favoritesJson);
  }

  Future<bool> isFavorite(String mangaId) async {
    final favorites = await getFavorites();
    return favorites.any((manga) => manga.id == mangaId);
  }

  Future<void> toggleFavorite(Manga manga) async {
    if (await isFavorite(manga.id)) {
      await removeFromFavorites(manga.id);
    } else {
      await addToFavorites(manga);
    }
  }

  Future<List<String>> getReadChapters() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_readChaptersKey) ?? [];
  }

  Future<void> markChapterAsRead(String chapterId) async {
    final prefs = await SharedPreferences.getInstance();
    final readChapters = await getReadChapters();

    if (!readChapters.contains(chapterId)) {
      readChapters.add(chapterId);
      await prefs.setStringList(_readChaptersKey, readChapters);
    }
  }

  Future<void> markChapterAsUnread(String chapterId) async {
    final prefs = await SharedPreferences.getInstance();
    final readChapters = await getReadChapters();

    readChapters.remove(chapterId);
    await prefs.setStringList(_readChaptersKey, readChapters);
  }

  Future<bool> isChapterRead(String chapterId) async {
    final readChapters = await getReadChapters();
    return readChapters.contains(chapterId);
  }

  Future<void> toggleChapterRead(String chapterId) async {
    if (await isChapterRead(chapterId)) {
      await markChapterAsUnread(chapterId);
    } else {
      await markChapterAsRead(chapterId);
    }
  }
}
