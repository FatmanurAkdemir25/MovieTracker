import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _searchHistoryKey = 'movie_search_history';
  static const String _watchlistCacheKey = 'movie_watchlist_cache';
  static const String _watchedCacheKey = 'movie_watched_cache';

  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  static Future<LocalStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  // --- Search History ---
  List<String> getSearchHistory() {
    return _prefs.getStringList(_searchHistoryKey) ?? [];
  }

  Future<void> addSearchQuery(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;

    final history = getSearchHistory();
    history.remove(cleanQuery);
    history.insert(0, cleanQuery);

    if (history.length > 10) {
      history.removeRange(10, history.length);
    }
    await _prefs.setStringList(_searchHistoryKey, history);
  }

  Future<void> clearSearchHistory() async {
    await _prefs.remove(_searchHistoryKey);
  }

  // --- Local Watchlist & Watched (Offline & Authless fallback) ---
  Set<int> getWatchlistIds() {
    final list = _prefs.getStringList(_watchlistCacheKey) ?? [];
    return list.map((e) => int.tryParse(e) ?? 0).where((id) => id > 0).toSet();
  }

  Future<void> toggleWatchlist(int movieId) async {
    final ids = getWatchlistIds();
    if (ids.contains(movieId)) {
      ids.remove(movieId);
    } else {
      ids.add(movieId);
    }
    await _prefs.setStringList(_watchlistCacheKey, ids.map((e) => e.toString()).toList());
  }

  Set<int> getWatchedIds() {
    final list = _prefs.getStringList(_watchedCacheKey) ?? [];
    return list.map((e) => int.tryParse(e) ?? 0).where((id) => id > 0).toSet();
  }

  Future<void> toggleWatched(int movieId) async {
    final ids = getWatchedIds();
    if (ids.contains(movieId)) {
      ids.remove(movieId);
    } else {
      ids.add(movieId);
    }
    await _prefs.setStringList(_watchedCacheKey, ids.map((e) => e.toString()).toList());
  }
}
