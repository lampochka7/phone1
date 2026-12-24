import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final dark = prefs.getBool('darkTheme') ?? false;
  final counter = prefs.getInt('counter') ?? 0;
  final db = await AppDb.open();
  runApp(MyApp(db: db, prefs: prefs, initialDark: dark, initialCounter: counter));
}

class AppDb {
  final Database db;
  AppDb(this.db);

  static Future<AppDb> open() async {
    final db = await openDatabase(
      p.join(await getDatabasesPath(), 'notes_app.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return AppDb(db);
  }

  Future<List<Note>> getNotes() async {
    final rows = await db.query('notes', orderBy: 'id DESC');
    return rows.map(Note.fromMap).toList();
  }

  Future<void> insert(String title) async {
    await db.insert('notes', {
      'title': title,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> delete(int id) async {
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}

class Note {
  final int id;
  final String title;
  final DateTime createdAt;
  Note({required this.id, required this.title, required this.createdAt});
  factory Note.fromMap(Map<String, dynamic> m) => Note(
        id: m['id'] as int,
        title: m['title'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
      );
}

class MyApp extends StatefulWidget {
  final AppDb db;
  final SharedPreferences prefs;
  final bool initialDark;
  final int initialCounter;
  const MyApp({super.key, required this.db, required this.prefs, required this.initialDark, required this.initialCounter});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _dark = widget.initialDark;
  void _toggleTheme(bool v) {
    setState(() => _dark = v);
    widget.prefs.setBool('darkTheme', v);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), useMaterial3: true),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark), useMaterial3: true),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: NotesPage(db: widget.db, prefs: widget.prefs, initialCounter: widget.initialCounter, dark: _dark, onThemeChanged: _toggleTheme),
    );
  }
}

class NotesPage extends StatefulWidget {
  final AppDb db;
  final SharedPreferences prefs;
  final int initialCounter;
  final bool dark;
  final ValueChanged<bool> onThemeChanged;
  const NotesPage({super.key, required this.db, required this.prefs, required this.initialCounter, required this.dark, required this.onThemeChanged});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  late int _counter = widget.initialCounter;
  List<Note> _notes = [];
  String _query = '';
  final _ctrl = TextEditingController();

  List<Note> get _filtered => _notes.where((n) => n.title.toLowerCase().contains(_query.toLowerCase())).toList();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notes = await widget.db.getNotes();
    setState(() => _notes = notes);
  }

  Future<void> _saveCounter() async => widget.prefs.setInt('counter', _counter);

  Future<void> _addNote() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    await widget.db.insert(text);
    _ctrl.clear();
    await _load();
  }

  Future<void> _delete(Note note) async {
    await widget.db.delete(note.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    return Scaffold(
      appBar: AppBar(title: const Text('Заметки (SQLite)')),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Тёмная тема (SharedPreferences)'),
            value: widget.dark,
            onChanged: widget.onThemeChanged,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('Счётчик: $_counter'),
                const SizedBox(width: 8),
                IconButton(onPressed: () { setState(() => _counter++); _saveCounter(); }, icon: const Icon(Icons.add)),
                IconButton(onPressed: () { setState(() { if (_counter > 0) _counter--; }); _saveCounter(); }, icon: const Icon(Icons.remove)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _ctrl,
              decoration: InputDecoration(
                labelText: 'Новая заметка',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(onPressed: _addNote, icon: const Icon(Icons.save)),
              ),
              onSubmitted: (_) => _addNote(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: const InputDecoration(labelText: 'Поиск по заметкам', prefixIcon: Icon(Icons.search)),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Нет заметок'))
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final note = items[i];
                      return Dismissible(
                        key: ValueKey(note.id),
                        background: Container(color: Colors.red),
                        onDismissed: (_) => _delete(note),
                        child: ListTile(
                          title: Text(note.title),
                          subtitle: Text('Создано: ${note.createdAt.toLocal().toString().substring(0, 16)}'),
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
