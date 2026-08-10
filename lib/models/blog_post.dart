class BlogPost {
  final int? id;
  final String title;
  final String author;
  final DateTime createdAt;
  final List<String> tags;
  final String contentMarkdown;

  BlogPost({
    this.id,
    required this.title,
    required this.author,
    required this.createdAt,
    required this.tags,
    required this.contentMarkdown,
  });

  BlogPost copyWith({
    int? id,
    String? title,
    String? author,
    DateTime? createdAt,
    List<String>? tags,
    String? contentMarkdown,
  }) {
    return BlogPost(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      createdAt: createdAt ?? this.createdAt,
      tags: tags ?? this.tags,
      contentMarkdown: contentMarkdown ?? this.contentMarkdown,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'author': author,
        'created_at': createdAt.toIso8601String(),
        'tags': tags.join(','),
        'content': contentMarkdown,
      };

  factory BlogPost.fromMap(Map<String, Object?> map) {
    final tagsField = map['tags'] as String? ?? '';
    return BlogPost(
      id: map['id'] as int?,
      title: map['title'] as String,
      author: map['author'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      tags: tagsField.isEmpty
          ? []
          : tagsField.split(',').map((t) => t.trim()).toList(),
      contentMarkdown: map['content'] as String,
    );
  }
}
