import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    print('[App] initState');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    print('[App] dispose');
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print('[AppLifecycle] $state');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo), useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class Book {
  final String title;
  final String author;
  const Book(this.title, this.author);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final books = const [
    Book('Чистый код', 'Роберт Мартин'),
    Book('Flutter в действии', 'Эрик Уиндмилл'),
    Book('Программирование на Dart', 'Кэти Уолрабан'),
  ];
  final Map<String, String> statuses = {};

  @override
  void initState() {
    super.initState();
    print('[HomeScreen] initState');
  }

  @override
  void dispose() {
    print('[HomeScreen] dispose');
    super.dispose();
  }

  Future<void> _openDetails(Book book) async {
    print('[HomeScreen] push -> DetailsScreen (${book.title})');
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => DetailsScreen(book: book)),
    );
    print('[HomeScreen] got result: $result');
    if (result != null) {
      setState(() => statuses[book.title] = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Список книг')),
      body: ListView.builder(
        itemCount: books.length,
        itemBuilder: (context, index) {
          final book = books[index];
          final status = statuses[book.title];
          return ListTile(
            leading: const Icon(Icons.book),
            title: Text(book.title),
            subtitle: Text(book.author),
            trailing: Text(status ?? 'Не открыта'),
            onTap: () => _openDetails(book),
          );
        },
      ),
    );
  }
}

class DetailsScreen extends StatefulWidget {
  final Book book;
  const DetailsScreen({super.key, required this.book});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  @override
  void initState() {
    super.initState();
    print('[DetailsScreen] initState (${widget.book.title})');
  }

  @override
  void dispose() {
    print('[DetailsScreen] dispose (${widget.book.title})');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.book.title)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.book.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Автор: ${widget.book.author}'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                print('[DetailsScreen] pop with result');
                Navigator.pop(context, 'Прочитано');
              },
              child: const Text('Отметить как прочитано и назад'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Назад'),
            ),
          ],
        ),
      ),
    );
  }
}
