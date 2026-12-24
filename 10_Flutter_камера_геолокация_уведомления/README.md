# Камера, геолокация, уведомления — практика

## Задание
- **Базовый:** кнопка "Выбрать фото" через `image_picker`, показать выбранное фото, отмена не должна ронять приложение.
- **Повышенный:** кнопка "Где я?" через `geolocator`, проверка/запрос разрешения, обработка отказа, вывод широты/долготы.
- **Творческий:** локальное уведомление по кнопке, разрешение на уведомления для Android 13, фото и координаты сохраняются между запусками.

## Зависимости (pubspec.yaml)
```yaml
dependencies:
  flutter:
    sdk: flutter
  image_picker: ^1.1.2
  geolocator: ^13.0.1
  flutter_local_notifications: ^17.2.3
  shared_preferences: ^2.2.3
  path_provider: ^2.1.4
```

## Разрешения
### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

### iOS (`ios/Runner/Info.plist`)
```xml
<key>NSCameraUsageDescription</key><string>Нужно для выбора фото</string>
<key>NSPhotoLibraryUsageDescription</key><string>Нужно для выбора фото</string>
<key>NSLocationWhenInUseUsageDescription</key><string>Нужно для определения координат</string>
```

## Что сделано
Экран с выбором фото, получением координат и локальным уведомлением. Данные (путь к фото, lat/lng) сохраняются в SharedPreferences.
