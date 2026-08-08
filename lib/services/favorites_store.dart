import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/favorite_repo.dart';

class FavoritesStore {
  static const _key = 'github_favorites';

  Future<List<FavoriteRepo>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => FavoriteRepo.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<FavoriteRepo> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(favorites.map((f) => f.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}
