class RepoSnapshot {
  final String fullName;
  final String? description;
  final int stars;
  final String? language;
  final String htmlUrl;
  final String ownerLogin;
  final String ownerAvatarUrl;

  RepoSnapshot({
    required this.fullName,
    required this.description,
    required this.stars,
    required this.language,
    required this.htmlUrl,
    required this.ownerLogin,
    required this.ownerAvatarUrl,
  });

  factory RepoSnapshot.fromJson(Map<String, dynamic> json) {
    final owner = json['owner'] as Map<String, dynamic>;
    return RepoSnapshot(
      fullName: json['full_name'] as String,
      description: json['description'] as String?,
      stars: json['stargazers_count'] as int,
      language: json['language'] as String?,
      htmlUrl: json['html_url'] as String,
      ownerLogin: owner['login'] as String,
      ownerAvatarUrl: owner['avatar_url'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'full_name': fullName,
        'description': description,
        'stargazers_count': stars,
        'language': language,
        'html_url': htmlUrl,
        'owner': {'login': ownerLogin, 'avatar_url': ownerAvatarUrl},
      };
}
