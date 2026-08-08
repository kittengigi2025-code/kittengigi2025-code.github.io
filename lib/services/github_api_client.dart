import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/repo_snapshot.dart';

sealed class GithubApiException implements Exception {}

class RepoNotFoundException implements GithubApiException {}

class RateLimitedException implements GithubApiException {}

class NetworkException implements GithubApiException {
  final Object cause;

  NetworkException(this.cause);
}

class GithubApiClient {
  final http.Client _client;

  GithubApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<RepoSnapshot> fetchRepo(String identifier) async {
    final uri = Uri.parse('https://api.github.com/repos/$identifier');

    http.Response response;
    try {
      response = await _client.get(uri);
    } catch (e) {
      throw NetworkException(e);
    }

    if (response.statusCode == 404) {
      throw RepoNotFoundException();
    }
    if (response.statusCode == 403) {
      throw RateLimitedException();
    }

    return RepoSnapshot.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
