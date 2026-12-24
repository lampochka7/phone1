import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await PostsCache.open();
  runApp(MyApp(db: db));
}

class Post {
  final int id;
  final String title;
  final String body;
  Post({required this.id, required this.title, required this.body});

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
        title: (json['title'] ?? '').toString(),
        body: (json['body'] ?? '').toString(),
      );

  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'body': body};
}

class PostsCache {
  final Database db;
  PostsCache(this.db);
  static Future<PostsCache> open() async {
    final db = await openDatabase(
      p.join(await getDatabasesPath(), 'posts_cache.db'),
      version: 1,
      onCreate: (db, v) => db.execute('CREATE TABLE posts(id INTEGER PRIMARY KEY, title TEXT, body TEXT)'),
    );
    return PostsCache(db);
  }

  Future<void> saveAll(List<Post> posts) async {
    final batch = db.batch();
    batch.delete('posts');
    for (final post in posts) {
      batch.insert('posts', post.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<Post>> readAll() async {
    final rows = await db.query('posts', orderBy: 'id ASC');
    return rows.map((r) => Post(id: r['id'] as int, title: r['title'] as String, body: r['body'] as String)).toList();
  }
}

class PostsRepository {
  final Dio dio;
  final PostsCache cache;
  PostsRepository(this.dio, this.cache);

  Future<List<Post>> fetchPosts() async {
    final res = await dio.get<List<dynamic>>('https://jsonplaceholder.typicode.com/posts');
    final data = res.data ?? [];
    final posts = data.map((e) => Post.fromJson(Map<String, dynamic>.from(e as Map))).take(30).toList();
    await cache.saveAll(posts);
    return posts;
  }

  Future<List<Post>> readCache() => cache.readAll();

  Future<Post> createPost(String title, String body) async {
    final res = await dio.post<Map<String, dynamic>>(
      'https://jsonplaceholder.typicode.com/posts',
      data: {'title': title, 'body': body, 'userId': 1},
      options: Options(headers: {'Content-Type': 'application/json; charset=UTF-8'}),
    );
    return Post.fromJson(Map<String, dynamic>.from(res.data ?? {}));
  }
}

class MyApp extends StatelessWidget {
  final PostsCache db;
  const MyApp({super.key, required this.db});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple), useMaterial3: true),
      home: PostsPage(repo: PostsRepository(Dio(), db)),
    );
  }
}

class PostsPage extends StatefulWidget {
  final PostsRepository repo;
  const PostsPage({super.key, required this.repo});
  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  bool _loading = true;
  String? _error;
  List<Post> _posts = [];
  bool _fromCache = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; _fromCache = false; });
    try {
      final posts = await widget.repo.fetchPosts();
      if (!mounted) return;
      setState(() { _posts = posts; _loading = false; });
    } catch (e) {
      final cached = await widget.repo.readCache();
      if (!mounted) return;
      if (cached.isNotEmpty) {
        setState(() { _posts = cached; _loading = false; _fromCache = true; _error = 'Нет сети, показан кэш. ($e)'; });
      } else {
        setState(() { _loading = false; _error = e.toString(); });
      }
    }
  }

  Future<void> _create() async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новый пост (POST)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Заголовок')),
            TextField(controller: bodyCtrl, decoration: const InputDecoration(labelText: 'Текст')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Отправить')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final created = await widget.repo.createPost(titleCtrl.text.trim(), bodyCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('POST успешно, id: ${created.id}')));
      setState(() => _posts.insert(0, created));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка отправки: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null && _posts.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48),
              const SizedBox(height: 12),
              Text('Ошибка: $_error', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: _load, child: const Text('Повторить')),
            ],
          ),
        ),
      );
    } else {
      body = Column(
        children: [
          if (_error != null)
            MaterialBanner(
              content: Text(_error!),
              actions: [TextButton(onPressed: _load, child: const Text('Обновить'))],
            ),
          Expanded(
            child: ListView.builder(
              itemCount: _posts.length,
              itemBuilder: (context, i) {
                final post = _posts[i];
                return ListTile(
                  leading: CircleAvatar(child: Text('${post.id}')),
                  title: Text(post.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PostDetailsPage(post: post))),
                );
              },
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_fromCache ? 'Посты (кэш)' : 'Посты из сети')),
      floatingActionButton: FloatingActionButton(onPressed: _create, child: const Icon(Icons.add)),
      body: body,
    );
  }
}

class PostDetailsPage extends StatelessWidget {
  final Post post;
  const PostDetailsPage({super.key, required this.post});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Пост #${post.id}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(post.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Text(post.body),
        ]),
      ),
    );
  }
}
