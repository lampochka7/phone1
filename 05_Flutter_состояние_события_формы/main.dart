import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.green), useMaterial3: true),
      home: const StateFormsPage(),
    );
  }
}

class StateFormsPage extends StatefulWidget {
  const StateFormsPage({super.key});
  @override
  State<StateFormsPage> createState() => _StateFormsPageState();
}

class _StateFormsPageState extends State<StateFormsPage> {
  int _counter = 0;
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _accepted = false;
  String _group = 'ИСП-31';
  String _name = '';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_accepted) return;
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Регистрация выполнена')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Состояние и формы')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Счётчик: $_counter', style: Theme.of(context).textTheme.headlineSmall),
          Text('Нажато: $_counter раз'),
          const SizedBox(height: 8),
          Row(
            children: [
              FilledButton.tonal(onPressed: () => setState(() => _counter--), child: const Text('-')),
              const SizedBox(width: 8),
              FilledButton(onPressed: () => setState(() => _counter++), child: const Text('+')),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: () => setState(() => _counter = 0), child: const Text('Сброс')),
            ],
          ),
          const Divider(height: 32),
          const Text('Форма регистрации', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(
              children: [
                LabeledField(
                  label: 'Имя',
                  controller: _nameCtrl,
                  onChanged: (v) => setState(() => _name = v),
                  validator: (v) => (v == null || v.trim().length < 2) ? 'Введите имя (мин. 2 символа)' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Введите email';
                    if (!v.contains('@')) return 'Некорректный email';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passCtrl,
                  decoration: const InputDecoration(labelText: 'Пароль', border: OutlineInputBorder()),
                  obscureText: true,
                  validator: (v) => (v == null || v.length < 6) ? 'Минимум 6 символов' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _group,
                  decoration: const InputDecoration(labelText: 'Группа', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'ИСП-31', child: Text('ИСП-31')),
                    DropdownMenuItem(value: 'ИСП-32', child: Text('ИСП-32')),
                    DropdownMenuItem(value: 'ИСП-33', child: Text('ИСП-33')),
                  ],
                  onChanged: (v) => setState(() => _group = v ?? _group),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Принимаю условия'),
                  value: _accepted,
                  onChanged: (v) => setState(() => _accepted = v),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _accepted ? _submit : null,
                    child: const Text('Зарегистрироваться'),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Текущее имя: $_name | Группа: $_group'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LabeledField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  const LabeledField({super.key, required this.label, required this.controller, this.validator, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: validator,
      onChanged: onChanged,
    );
  }
}
