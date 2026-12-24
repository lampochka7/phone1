import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'post_repository.dart';
import 'posts_view_model.dart';
import 'posts_screen.dart';

void main() {
  final repository = ApiPostRepository(Dio());
  runApp(
    ChangeNotifierProvider(
      create: (_) => PostsViewModel(repository),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo), useMaterial3: true),
      home: const PostsScreen(),
    );
  }
}
