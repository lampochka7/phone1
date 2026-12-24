// Практика: Основы Dart (DartPad)
// Базовый + Повышенный + Творческий уровни

class Book {
  final String title;
  final int pages;
  final String? nickname; // поле-прозвище, может быть null

  Book({required this.title, required this.pages, this.nickname});

  @override
  String toString() {
    final nick = nickname ?? 'без прозвища';
    return 'Book(title: $title, pages: $pages, nickname: $nick)';
  }
}

class AudioBook extends Book {
  final int minutes;

  AudioBook({
    required super.title,
    required super.pages,
    required this.minutes,
    super.nickname,
  });

  String listen() => 'Слушаем "$title" ($minutes мин.)';
}

int maxOf(int a, int b) {
  return a > b ? a : b;
}

void main() {
  // Базовый уровень
  final String name = 'Алексей';
  final int age = 20;
  print('Меня зовут $name, мне $age лет.');

  final bigger = maxOf(10, 25);
  print('Большее из 10 и 25: $bigger');

  // Повышенный уровень
  final books = <Book>[
    Book(title: 'Война и мир', pages: 1225),
    Book(title: 'Мастер и Маргарита', pages: 480, nickname: 'Булгаковская классика'),
    Book(title: 'Чистый код', pages: 464),
  ];

  for (final book in books) {
    print('Книга: ${book.title}, страниц: ${book.pages}');
  }

  // Творческий уровень
  final special = Book(title: 'Dart в действии', pages: 300, nickname: null);
  print('Прозвище: ${special.nickname ?? 'не задано'}');

  final audio = AudioBook(title: 'Flutter для начинающих', pages: 200, minutes: 350, nickname: 'аудио');
  print(audio);
  print(audio.listen());
}
