import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange), useMaterial3: true),
      home: const BooksPage(),
    );
  }
}

class Book {
  final int id;
  final String title;
  final String author;
  final String description;
  Book({required this.id, required this.title, required this.author, required this.description});
}

class BooksPage extends StatefulWidget {
  const BooksPage({super.key});
  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  final _searchCtrl = TextEditingController();
  bool _grid = false;
  int _nextId = 6;
  final List<Book> _books = [
    Book(id: 1, title: 'Чистый код', author: 'Роберт Мартин', description: 'Практики написания понятного и поддерживаемого кода.'),
    Book(id: 2, title: 'Flutter в действии', author: 'Эрик Уиндмилл', description: 'Практическое руководство по созданию приложений на Flutter.'),
    Book(id: 3, title: 'Программирование на Dart', author: 'Кэти Уолрабан', description: 'Основы языка Dart и подходы к разработке.'),
    Book(id: 4, title: 'Паттерны проектирования', author: 'GoF', description: 'Классические паттерны объектно-ориентированного проектирования.'),
    Book(id: 5, title: 'Грокаем алгоритмы', author: 'Адитья Бхаргава', description: 'Наглядное введение в алгоритмы и структуры данных.'),
  ];

  String get _query => _searchCtrl.text.trim().toLowerCase();
  List<Book> get _filtered => _books.where((b) => b.title.toLowerCase().contains(_query) || b.author.toLowerCase().contains(_query)).toList();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _addBook() async {
    final titleCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новая книга'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Название')),
            TextField(controller: authorCtrl, decoration: const InputDecoration(labelText: 'Автор')),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Описание')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Добавить')),
        ],
      ),
    );
    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
      setState(() {
        _books.add(Book(id: _nextId++, title: titleCtrl.text.trim(), author: authorCtrl.text.trim(), description: descCtrl.text.trim()));
      });
    }
  }

  void _open(Book book) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailsPage(book: book)));
  }

  void _remove(Book book) {
    setState(() => _books.removeWhere((b) => b.id == book.id));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Удалено: ${book.title}')));
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Каталог книг'),
        actions: [
          IconButton(
            tooltip: _grid ? 'Список' : 'Сетка',
            onPressed: () => setState(() => _grid = !_grid),
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(onPressed: _addBook, child: const Icon(Icons.add)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(labelText: 'Поиск', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Ничего не найдено'))
                : _grid
                    ? GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.1, crossAxisSpacing: 8, mainAxisSpacing: 8),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final book = items[index];
                          return InkWell(
                            onTap: () => _open(book),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.menu_book),
                                    const SizedBox(height: 8),
                                    Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 2),
                                    const SizedBox(height: 4),
                                    Text(book.author),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final book = items[index];
                          return Dismissible(
                            key: ValueKey(book.id),
                            background: Container(color: Colors.redAccent, alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: 16), child: const Icon(Icons.delete, color: Colors.white)),
                            secondaryBackground: Container(color: Colors.redAccent, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Icon(Icons.delete, color: Colors.white)),
                            onDismissed: (_) => _remove(book),
                            child: ListTile(
                              leading: CircleAvatar(child: Text(book.title[0])),
                              title: Text(book.title),
                              subtitle: Text(book.author),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _open(book),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class BookDetailsPage extends StatelessWidget {
  final Book book;
  const BookDetailsPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(book.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Автор: ${book.author}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Text(book.description),
          ],
        ),
      ),
    );
  }
}
