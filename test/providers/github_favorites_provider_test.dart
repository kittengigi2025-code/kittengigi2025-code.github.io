import 'package:flutter_test/flutter_test.dart';
import 'package:thousandgloss/models/favorite_repo.dart';
import 'package:thousandgloss/models/repo_snapshot.dart';
import 'package:thousandgloss/providers/github_favorites_provider.dart';
import 'package:thousandgloss/services/favorites_store.dart';
import 'package:thousandgloss/services/github_api_client.dart';

RepoSnapshot _sampleSnapshot(String id, {int stars = 1}) {
  return RepoSnapshot(
    fullName: id,
    description: 'a repo',
    stars: stars,
    language: 'Dart',
    htmlUrl: 'https://github.com/$id',
    ownerLogin: id.split('/').first,
    ownerAvatarUrl: 'https://avatars.githubusercontent.com/${id.split('/').first}',
  );
}

class FakeGithubApiClient extends GithubApiClient {
  final Map<String, RepoSnapshot> responses = {};
  final Map<String, Object> errors = {};

  @override
  Future<RepoSnapshot> fetchRepo(String identifier) async {
    if (errors.containsKey(identifier)) throw errors[identifier]!;
    final snapshot = responses[identifier];
    if (snapshot == null) throw RepoNotFoundException();
    return snapshot;
  }
}

class FakeFavoritesStore extends FavoritesStore {
  List<FavoriteRepo> saved = [];

  @override
  Future<List<FavoriteRepo>> load() async => saved;

  @override
  Future<void> save(List<FavoriteRepo> favorites) async {
    saved = favorites;
  }
}

void main() {
  test('addFavorite fetches and persists a valid new repo', () async {
    final apiClient = FakeGithubApiClient();
    apiClient.responses['flutter/flutter'] = _sampleSnapshot('flutter/flutter');
    final store = FakeFavoritesStore();
    final provider = GithubFavoritesProvider(apiClient: apiClient, store: store);
    await provider.loadFavorites();

    final error = await provider.addFavorite('flutter/flutter');

    expect(error, isNull);
    expect(provider.items, hasLength(1));
    expect(provider.items.single.favorite.id, 'flutter/flutter');
    expect(store.saved, hasLength(1));
  });

  test('addFavorite rejects unparseable input without calling the API', () async {
    final apiClient = FakeGithubApiClient();
    final store = FakeFavoritesStore();
    final provider = GithubFavoritesProvider(apiClient: apiClient, store: store);
    await provider.loadFavorites();

    final error = await provider.addFavorite('not a repo');

    expect(error, isNotNull);
    expect(provider.items, isEmpty);
  });

  test('addFavorite rejects a repo that is already favorited', () async {
    final apiClient = FakeGithubApiClient();
    apiClient.responses['flutter/flutter'] = _sampleSnapshot('flutter/flutter');
    final store = FakeFavoritesStore();
    final provider = GithubFavoritesProvider(apiClient: apiClient, store: store);
    await provider.loadFavorites();
    await provider.addFavorite('flutter/flutter');

    final error = await provider.addFavorite('flutter/flutter');

    expect(error, isNotNull);
    expect(provider.items, hasLength(1));
  });

  test('removeFavorite removes the item and persists', () async {
    final apiClient = FakeGithubApiClient();
    apiClient.responses['flutter/flutter'] = _sampleSnapshot('flutter/flutter');
    final store = FakeFavoritesStore();
    final provider = GithubFavoritesProvider(apiClient: apiClient, store: store);
    await provider.loadFavorites();
    await provider.addFavorite('flutter/flutter');

    await provider.removeFavorite('flutter/flutter');

    expect(provider.items, isEmpty);
    expect(store.saved, isEmpty);
  });

  test('refreshAll keeps the stale snapshot and records an error on per-item failure', () async {
    final apiClient = FakeGithubApiClient();
    apiClient.responses['flutter/flutter'] = _sampleSnapshot('flutter/flutter', stars: 1);
    apiClient.responses['dart-lang/sdk'] = _sampleSnapshot('dart-lang/sdk', stars: 1);
    final store = FakeFavoritesStore();
    final provider = GithubFavoritesProvider(apiClient: apiClient, store: store);
    await provider.loadFavorites();
    await provider.addFavorite('flutter/flutter');
    await provider.addFavorite('dart-lang/sdk');

    apiClient.responses['flutter/flutter'] = _sampleSnapshot('flutter/flutter', stars: 2);
    apiClient.errors['dart-lang/sdk'] = NetworkException('offline');

    await provider.refreshAll();

    final flutter = provider.items.firstWhere((i) => i.favorite.id == 'flutter/flutter');
    final dartSdk = provider.items.firstWhere((i) => i.favorite.id == 'dart-lang/sdk');
    expect(flutter.favorite.snapshot?.stars, 2);
    expect(flutter.error, isNull);
    expect(dartSdk.favorite.snapshot?.stars, 1);
    expect(dartSdk.error, isNotNull);
  });

  test('addFavorite returns an error message instead of throwing when the repo does not exist', () async {
    final apiClient = FakeGithubApiClient();
    final store = FakeFavoritesStore();
    final provider = GithubFavoritesProvider(apiClient: apiClient, store: store);
    await provider.loadFavorites();

    final error = await provider.addFavorite('nope/nope');

    expect(error, isNotNull);
    expect(provider.items, isEmpty);
  });

  test('addFavorite rejects a duplicate regardless of case', () async {
    final apiClient = FakeGithubApiClient();
    apiClient.responses['flutter/flutter'] = _sampleSnapshot('flutter/flutter');
    final store = FakeFavoritesStore();
    final provider = GithubFavoritesProvider(apiClient: apiClient, store: store);
    await provider.loadFavorites();
    await provider.addFavorite('flutter/flutter');

    final error = await provider.addFavorite('Flutter/Flutter');

    expect(error, isNotNull);
    expect(provider.items, hasLength(1));
  });

  test('restoreFavorite re-adds a removed item without calling the API', () async {
    final apiClient = FakeGithubApiClient();
    apiClient.responses['flutter/flutter'] = _sampleSnapshot('flutter/flutter');
    final store = FakeFavoritesStore();
    final provider = GithubFavoritesProvider(apiClient: apiClient, store: store);
    await provider.loadFavorites();
    await provider.addFavorite('flutter/flutter');
    final removedItem = provider.items.single;
    await provider.removeFavorite('flutter/flutter');
    apiClient.errors['flutter/flutter'] = NetworkException('offline');

    await provider.restoreFavorite(removedItem);

    expect(provider.items, hasLength(1));
    expect(provider.items.single.favorite.snapshot?.stars, 1);
    expect(store.saved, hasLength(1));
  });
}
