import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Recently played and favorite games, kept on the phone (the website keeps
/// the same two lists in the browser's localStorage).
class Store extends ChangeNotifier {
  Store._(this._prefs);
  final SharedPreferences _prefs;

  static Future<Store> load() async => Store._(await SharedPreferences.getInstance());

  List<String> get recent => _prefs.getStringList('recent') ?? const [];
  List<String> get favorites => _prefs.getStringList('favorites') ?? const [];

  bool isFavorite(String slug) => favorites.contains(slug);

  Future<void> played(String slug) async {
    await _prefs.setStringList('recent', [slug, ...recent.where((s) => s != slug)].take(60).toList());
    notifyListeners();
  }

  /// Returns true when the game is now a favorite.
  Future<bool> toggleFavorite(String slug) async {
    final had = isFavorite(slug);
    await _prefs.setStringList('favorites', had ? favorites.where((s) => s != slug).toList() : [slug, ...favorites]);
    notifyListeners();
    return !had;
  }

  Future<void> clearRecent() async {
    await _prefs.remove('recent');
    notifyListeners();
  }
}
