import 'package:dio/dio.dart';
import 'post.dart';

abstract class PostRepository {
  Future<List<Post>> fetchPosts();
}

class ApiPostRepository implements PostRepository {
  final Dio dio;
  ApiPostRepository(this.dio);

  @override
  Future<List<Post>> fetchPosts() async {
    final res = await dio.get<List<dynamic>>('https://jsonplaceholder.typicode.com/posts');
    final data = res.data ?? [];
    return data.map((e) => Post.fromJson(Map<String, dynamic>.from(e as Map))).take(20).toList();
  }
}

class FakePostRepository implements PostRepository {
  final bool shouldFail;
  FakePostRepository({this.shouldFail = false});

  @override
  Future<List<Post>> fetchPosts() async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (shouldFail) throw Exception('Network error');
    return const [
      Post(id: 1, title: 'Тестовый пост', body: 'Тело поста'),
      Post(id: 2, title: 'Второй пост', body: 'Ещё текст'),
    ];
  }
}
