import 'package:flutter/foundation.dart';
import 'post.dart';
import 'post_repository.dart';

enum LoadState { idle, loading, success, error }

class PostsViewModel extends ChangeNotifier {
  final PostRepository repository;
  PostsViewModel(this.repository);

  LoadState _state = LoadState.idle;
  List<Post> _posts = [];
  String? _error;

  LoadState get state => _state;
  List<Post> get posts => _posts;
  String? get error => _error;

  Future<void> load() async {
    _state = LoadState.loading;
    _error = null;
    notifyListeners();
    try {
      _posts = await repository.fetchPosts();
      _state = LoadState.success;
    } catch (e) {
      _error = e.toString();
      _state = LoadState.error;
    }
    notifyListeners();
  }
}
