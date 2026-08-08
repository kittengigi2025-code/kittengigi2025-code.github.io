import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thousandgloss/models/favorite_repo.dart';
import 'package:thousandgloss/models/repo_snapshot.dart';
import 'package:thousandgloss/services/favorites_store.dart';

void main() {
  test('load returns an empty list when nothing is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final store = FavoritesStore();

    final favorites = await store.load();

    expect(favorites, isEmpty);
  });

  test('save then load round-trips the favorite list', () async {
    SharedPreferences.setMockInitialValues({});
    final store = FavoritesStore();
    final favorite = FavoriteRepo(
      id: 'flutter/flutter',
      snapshot: RepoSnapshot(
        fullName: 'flutter/flutter',
        description: 'UI toolkit',
        stars: 42,
        language: 'Dart',
        htmlUrl: 'https://github.com/flutter/flutter',
        ownerLogin: 'flutter',
        ownerAvatarUrl: 'https://avatars.githubusercontent.com/flutter',
      ),
      lastUpdated: DateTime.utc(2026, 1, 1),
    );

    await store.save([favorite]);
    final loaded = await store.load();

    expect(loaded, hasLength(1));
    expect(loaded.single.id, 'flutter/flutter');
    expect(loaded.single.snapshot?.stars, 42);
    expect(loaded.single.lastUpdated, DateTime.utc(2026, 1, 1));
  });
}
