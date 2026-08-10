import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/blog_post.dart';

class BlogRepository {
  Database? _db;

  Future<Database> _database() async {
    final existing = _db;
    if (existing != null) return existing;

    final dbPath = await getDatabasesPath();
    final db = await openDatabase(
      p.join(dbPath, 'blog.db'),
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE posts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            created_at TEXT NOT NULL,
            tags TEXT NOT NULL,
            content TEXT NOT NULL
          )
        ''');
      },
    );
    _db = db;
    return db;
  }

  Future<List<BlogPost>> listAll() async {
    final db = await _database();
    final rows = await db.query('posts', orderBy: 'created_at DESC');
    return rows.map(BlogPost.fromMap).toList();
  }

  Future<BlogPost> insert(BlogPost post) async {
    final db = await _database();
    final id = await db.insert('posts', post.toMap()..remove('id'));
    return post.copyWith(id: id);
  }

  Future<void> update(BlogPost post) async {
    final db = await _database();
    await db.update(
      'posts',
      post.toMap(),
      where: 'id = ?',
      whereArgs: [post.id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _database();
    await db.delete('posts', where: 'id = ?', whereArgs: [id]);
  }
}
