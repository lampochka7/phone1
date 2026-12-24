import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'posts_view_model.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});
  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<PostsViewModel>().load());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PostsViewModel>();

    Widget body;
    switch (vm.state) {
      case LoadState.idle:
      case LoadState.loading:
        body = const Center(child: CircularProgressIndicator());
        break;
      case LoadState.error:
        body = Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Ошибка: ${vm.error}'),
              const SizedBox(height: 8),
              FilledButton(onPressed: vm.load, child: const Text('Повторить')),
            ],
          ),
        );
        break;
      case LoadState.success:
        body = ListView.builder(
          itemCount: vm.posts.length,
          itemBuilder: (context, i) {
            final post = vm.posts[i];
            return ListTile(
              leading: CircleAvatar(child: Text('${post.id}')),
              title: Text(post.title),
              subtitle: Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            );
          },
        );
        break;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Посты (MVVM)')),
      body: body,
    );
  }
}
