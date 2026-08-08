import 'package:flutter/foundation.dart';

import '../models/favorite_repo.dart';
import '../services/favorites_store.dart';
import '../services/github_api_client.dart';
import '../services/repo_identifier.dart';

class FavoriteItemState {
  final FavoriteRepo favorite;
  final bool isLoading;
  final String? error;

  FavoriteItemState({
    required this.favorite,
    this.isLoading = false,
    this.error,
  });

  // isLoading/error default to false/null (not "keep current") — every
  // refresh transition should fully declare its own loading/error status
  // rather than silently carry the previous one forward.
  String get subtitleText {
    final snapshot = favorite.snapshot;
    if (snapshot == null) return error ?? '加载中...';
    final stale = error != null ? ' · 数据可能不是最新' : '';
    return '${snapshot.description ?? ''}\n'
        '⭐ ${snapshot.stars} · ${snapshot.language ?? '未知语言'}$stale';
  }

  FavoriteItemState copyWith({
    FavoriteRepo? favorite,
    bool isLoading = false,
    String? error,
  }) {
    return FavoriteItemState(
      favorite: favorite ?? this.favorite,
      isLoading: isLoading,
      error: error,
    );
  }
}

class GithubFavoritesProvider with ChangeNotifier {
  final GithubApiClient _apiClient;
  final FavoritesStore _store;

  List<FavoriteItemState> _items = [];
  bool _isLoading = true;

  GithubFavoritesProvider({GithubApiClient? apiClient, FavoritesStore? store})
      : _apiClient = apiClient ?? GithubApiClient(),
        _store = store ?? FavoritesStore();

  List<FavoriteItemState> get items => _items;
  bool get isLoading => _isLoading;

  Future<void> loadFavorites() async {
    final favorites = await _store.load();
    _items = favorites.map((f) => FavoriteItemState(favorite: f)).toList();
    _isLoading = false;
    notifyListeners();
    await refreshAll();
  }

  Future<String?> addFavorite(String input) async {
    final id = parseRepoIdentifier(input);
    if (id == null) return '不是合法的 owner/repo 或 GitHub 链接';
    final normalizedId = id.toLowerCase();
    if (_items.any((i) => i.favorite.id.toLowerCase() == normalizedId)) {
      return '已经收藏过了';
    }

    try {
      final snapshot = await _apiClient.fetchRepo(id);
      final favorite = FavoriteRepo(
        id: id,
        snapshot: snapshot,
        lastUpdated: DateTime.now(),
      );
      _items = [..._items, FavoriteItemState(favorite: favorite)];
      await _persist();
      notifyListeners();
      return null;
    } catch (e) {
      return _errorMessage(e);
    }
  }

  Future<void> restoreFavorite(FavoriteItemState item) async {
    if (_items.any((i) => i.favorite.id == item.favorite.id)) return;
    _items = [..._items, item];
    await _persist();
    notifyListeners();
  }

  Future<void> refreshAll() async {
    await Future.wait(_items.map((item) => _refreshOne(item.favorite.id)));
  }

  Future<void> _refreshOne(String id) async {
    _replaceItem(id, (item) => item.copyWith(isLoading: true));
    notifyListeners();

    try {
      final snapshot = await _apiClient.fetchRepo(id);
      _replaceItem(id, (item) => item.copyWith(
            favorite: item.favorite.copyWith(
              snapshot: snapshot,
              lastUpdated: DateTime.now(),
            ),
          ));
      await _persist();
    } catch (e) {
      _replaceItem(id, (item) => item.copyWith(error: _errorMessage(e)));
    }
    notifyListeners();
  }

  void _replaceItem(
    String id,
    FavoriteItemState Function(FavoriteItemState item) update,
  ) {
    _items = _items
        .map((item) => item.favorite.id == id ? update(item) : item)
        .toList();
  }

  String _errorMessage(Object error) {
    return switch (error) {
      RepoNotFoundException() => '找不到这个仓库',
      RateLimitedException() => 'GitHub API 请求超限，稍后再试',
      NetworkException() => '网络请求失败，显示的是上次的缓存数据',
      _ => '刷新失败',
    };
  }

  Future<void> removeFavorite(String id) async {
    _items = _items.where((i) => i.favorite.id != id).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() {
    return _store.save(_items.map((i) => i.favorite).toList());
  }
}
