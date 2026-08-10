import 'package:flutter/foundation.dart';

import '../models/blog_post.dart';
import '../services/blog_repository.dart';

class BlogProvider with ChangeNotifier {
  final BlogRepository _repository;

  List<BlogPost> _posts = [];
  bool _isLoading = true;
  // sqflite has no web implementation. Rather than let that surface as an
  // unhandled exception at app startup (loadPosts runs unconditionally in
  // main()), track it as a normal state the UI can show a message for.
  bool _isUnavailable = false;

  BlogProvider({BlogRepository? repository})
      : _repository = repository ?? BlogRepository();

  List<BlogPost> get posts => _posts;
  bool get isLoading => _isLoading;
  bool get isUnavailable => _isUnavailable;

  Future<void> loadPosts() async {
    try {
      _posts = await _repository.listAll();
    } catch (e) {
      debugPrint('Blog storage unavailable: $e');
      _isUnavailable = true;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPost(BlogPost post) async {
    if (_isUnavailable) return;
    final saved = await _repository.insert(post);
    _posts = [saved, ..._posts];
    notifyListeners();
  }

  Future<void> updatePost(BlogPost post) async {
    if (_isUnavailable) return;
    await _repository.update(post);
    _posts = _posts.map((p) => p.id == post.id ? post : p).toList();
    notifyListeners();
  }

  Future<void> deletePost(int id) async {
    if (_isUnavailable) return;
    await _repository.delete(id);
    _posts = _posts.where((p) => p.id != id).toList();
    notifyListeners();
  }
}
