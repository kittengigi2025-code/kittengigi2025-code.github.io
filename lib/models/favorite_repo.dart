import 'repo_snapshot.dart';

class FavoriteRepo {
  final String id;
  final RepoSnapshot? snapshot;
  final DateTime? lastUpdated;

  FavoriteRepo({required this.id, this.snapshot, this.lastUpdated});

  FavoriteRepo copyWith({RepoSnapshot? snapshot, DateTime? lastUpdated}) {
    return FavoriteRepo(
      id: id,
      snapshot: snapshot ?? this.snapshot,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  factory FavoriteRepo.fromJson(Map<String, dynamic> json) {
    final snapshotJson = json['snapshot'] as Map<String, dynamic>?;
    final lastUpdatedString = json['lastUpdated'] as String?;
    return FavoriteRepo(
      id: json['id'] as String,
      snapshot:
          snapshotJson == null ? null : RepoSnapshot.fromJson(snapshotJson),
      lastUpdated:
          lastUpdatedString == null ? null : DateTime.parse(lastUpdatedString),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'snapshot': snapshot?.toJson(),
        'lastUpdated': lastUpdated?.toIso8601String(),
      };
}
