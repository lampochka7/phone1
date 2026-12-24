import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

final FlutterLocalNotificationsPlugin notifications = FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidInit);
  await notifications.initialize(initSettings);

  final prefs = await SharedPreferences.getInstance();
  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;
  const MyApp({super.key, required this.prefs});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal), useMaterial3: true),
      home: DeviceFeaturesPage(prefs: prefs),
    );
  }
}

class DeviceFeaturesPage extends StatefulWidget {
  final SharedPreferences prefs;
  const DeviceFeaturesPage({super.key, required this.prefs});
  @override
  State<DeviceFeaturesPage> createState() => _DeviceFeaturesPageState();
}

class _DeviceFeaturesPageState extends State<DeviceFeaturesPage> {
  final _picker = ImagePicker();
  File? _photo;
  String _locationStatus = 'Координаты ещё не получены';
  bool _loadingLocation = false;

  @override
  void initState() {
    super.initState();
    _restore();
    _requestNotificationPermission();
  }

  void _restore() {
    final path = widget.prefs.getString('photo_path');
    final lat = widget.prefs.getDouble('lat');
    final lng = widget.prefs.getDouble('lng');
    if (path != null && File(path).existsSync()) {
      _photo = File(path);
    }
    if (lat != null && lng != null) {
      _locationStatus = 'Сохранённые координаты: $lat, $lng';
    }
    setState(() {});
  }

  Future<void> _requestNotificationPermission() async {
    final android = notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  Future<void> _pickPhoto() async {
    try {
      final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return; // отмена — не падаем
      setState(() => _photo = File(picked.path));
      await widget.prefs.setString('photo_path', picked.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Не удалось выбрать фото: $e')));
    }
  }

  Future<void> _getLocation() async {
    setState(() { _loadingLocation = true; _locationStatus = 'Определяем местоположение...'; });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _locationStatus = 'Службы геолокации отключены. Включите GPS.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        setState(() => _locationStatus = 'Разрешение на геолокацию отклонено.');
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() => _locationStatus = 'Разрешение запрещено навсегда. Откройте настройки приложения.');
        return;
      }

      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      await widget.prefs.setDouble('lat', pos.latitude);
      await widget.prefs.setDouble('lng', pos.longitude);
      setState(() => _locationStatus = 'Широта: ${pos.latitude}\nДолгота: ${pos.longitude}');
    } catch (e) {
      setState(() => _locationStatus = 'Ошибка получения координат: $e');
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  Future<void> _showNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'main_channel',
      'Основные уведомления',
      channelDescription: 'Канал для практики',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await notifications.show(0, 'Практика Flutter', 'Локальное уведомление работает!', details);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Фото, геолокация, уведомления')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Фото', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_photo != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(_photo!, height: 220, fit: BoxFit.cover),
            )
          else
            Container(
              height: 180,
              decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(12)),
              child: const Center(child: Text('Фото не выбрано')),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(onPressed: _pickPhoto, icon: const Icon(Icons.photo), label: const Text('Выбрать фото')),

          const Divider(height: 32),
          const Text('Геолокация', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(_locationStatus),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _loadingLocation ? null : _getLocation,
            icon: const Icon(Icons.my_location),
            label: Text(_loadingLocation ? 'Определяем...' : 'Где я?'),
          ),

          const Divider(height: 32),
          const Text('Уведомление', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _showNotification,
            icon: const Icon(Icons.notifications),
            label: const Text('Показать уведомление'),
          ),
        ],
      ),
    );
  }
}
