import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Водный баланс',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlue),
        useMaterial3: true,
      ),
      home: const WaterTrackerPage(),
    );
  }
}

class WaterTrackerPage extends StatefulWidget {
  const WaterTrackerPage({super.key});

  @override
  State<WaterTrackerPage> createState() => _WaterTrackerPageState();
}

class _WaterTrackerPageState extends State<WaterTrackerPage> {
  int _glasses = 0;
  final int _goal = 8;

  void _increment() {
    setState(() {
      _glasses++;
    });
  }

  void _decrement() {
    setState(() {
      if (_glasses > 0) _glasses--;
    });
  }

  void _reset() {
    setState(() {
      _glasses = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_glasses / _goal).clamp(0.0, 1.0);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Водный баланс'),
        actions: [
          IconButton(onPressed: _reset, tooltip: 'Сбросить', icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_drink, size: 72, color: Colors.lightBlue),
              const SizedBox(height: 16),
              const Text(
                'Стаканов воды сегодня:',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                '$_glasses / $_goal',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(value: progress, minHeight: 10),
              const SizedBox(height: 12),
              Text(
                _glasses >= _goal ? 'Цель достигнута! Отлично!' : 'Осталось: ${_goal - _glasses}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.tonal(
                    onPressed: _decrement,
                    child: const Text('- 1 стакан'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _increment,
                    child: const Text('+ 1 стакан'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
