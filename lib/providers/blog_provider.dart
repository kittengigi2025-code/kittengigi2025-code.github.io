import 'package:flutter/foundation.dart';

import '../models/blog_post.dart';
import '../services/blog_repository.dart';

class BlogProvider with ChangeNotifier {
  final BlogRepository _repository;

  List<BlogPost> _posts = [];
  bool _isLoading = true;

  BlogProvider({BlogRepository? repository})
      : _repository = repository ?? BlogRepository();

  List<BlogPost> get posts => _posts;
  bool get isLoading => _isLoading;

  Future<void> loadPosts() async {
    _posts = await _repository.listAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPost(BlogPost post) async {
    final saved = await _repository.insert(post);
    _posts = [saved, ..._posts];
    notifyListeners();
  }

  Future<void> updatePost(BlogPost post) async {
    await _repository.update(post);
    _posts = _posts.map((p) => p.id == post.id ? post : p).toList();
    notifyListeners();
  }

  Future<void> deletePost(int id) async {
    await _repository.delete(id);
    _posts = _posts.where((p) => p.id != id).toList();
    notifyListeners();
  }
}
