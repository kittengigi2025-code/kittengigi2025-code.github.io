import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:thousandgloss/services/github_api_client.dart';

void main() {
  test('parses a successful response into a RepoSnapshot', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'full_name': 'flutter/flutter',
          'description': 'Flutter makes it easy and fast to build apps.',
          'stargazers_count': 12345,
          'language': 'Dart',
          'html_url': 'https://github.com/flutter/flutter',
          'owner': {
            'login': 'flutter',
            'avatar_url': 'https://avatars.githubusercontent.com/flutter',
          },
        }),
        200,
      );
    });
    final apiClient = GithubApiClient(client: client);

    final snapshot = await apiClient.fetchRepo('flutter/flutter');

    expect(snapshot.fullName, 'flutter/flutter');
    expect(
      snapshot.description,
      'Flutter makes it easy and fast to build apps.',
    );
    expect(snapshot.stars, 12345);
    expect(snapshot.language, 'Dart');
    expect(snapshot.htmlUrl, 'https://github.com/flutter/flutter');
    expect(snapshot.ownerLogin, 'flutter');
    expect(
      snapshot.ownerAvatarUrl,
      'https://avatars.githubusercontent.com/flutter',
    );
  });

  test('throws RepoNotFoundException on a 404 response', () async {
    final client = MockClient((request) async {
      return http.Response('{"message": "Not Found"}', 404);
    });
    final apiClient = GithubApiClient(client: client);

    expect(
      () => apiClient.fetchRepo('nope/nope'),
      throwsA(isA<RepoNotFoundException>()),
    );
  });

  test('throws RateLimitedException on a 403 response', () async {
    final client = MockClient((request) async {
      return http.Response('{"message": "API rate limit exceeded"}', 403);
    });
    final apiClient = GithubApiClient(client: client);

    expect(
      () => apiClient.fetchRepo('flutter/flutter'),
      throwsA(isA<RateLimitedException>()),
    );
  });

  test('throws NetworkException when the request throws', () async {
    final client = MockClient((request) async {
      throw http.ClientException('Failed host lookup');
    });
    final apiClient = GithubApiClient(client: client);

    expect(
      () => apiClient.fetchRepo('flutter/flutter'),
      throwsA(isA<NetworkException>()),
    );
  });
}
