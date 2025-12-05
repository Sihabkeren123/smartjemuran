import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    try {
      const AndroidInitializationSettings androidInitializationSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosInitializationSettings =
      DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings =
      InitializationSettings(
        android: androidInitializationSettings,
        iOS: iosInitializationSettings,
      );

      await flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          // Handle notification tap
          print('Notification tapped: ${response.payload}');
        },
      );

      _isInitialized = true;
      print('✅ NotificationService initialized successfully');
    } catch (e) {
      print('❌ Error initializing NotificationService: $e');
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? channelId,
    String? channelName,
  }) async {
    if (!_isInitialized) {
      print('⚠️ NotificationService not initialized, initializing now...');
      await initialize();
    }

    try {
      const AndroidNotificationDetails androidNotificationDetails =
      AndroidNotificationDetails(
        'smart_jemuran_channel', // channelId
        'Smart Jemuran Notifications', // channelName
        channelDescription: 'Notifications for Smart Jemuran App',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        showWhen: true,
      );

      const DarwinNotificationDetails iosNotificationDetails =
      DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetails,
        iOS: iosNotificationDetails,
      );

      await flutterLocalNotificationsPlugin.show(
        id,
        title,
        body,
        notificationDetails,
      );

      print('✅ Notification shown: $title');
    } catch (e) {
      print('❌ Error showing notification: $e');
    }
  }

  Future<void> showSuccessNotification(String message) async {
    await showNotification(
      id: 1,
      title: 'Test Koneksi Berhasil! ✅',
      body: message,
    );
  }

  Future<void> showErrorNotification(String message) async {
    await showNotification(
      id: 2,
      title: 'Test Koneksi Gagal! ❌',
      body: message,
    );
  }

  Future<void> showRainNotification() async {
    await showNotification(
      id: 3,
      title: 'Hujan Terdeteksi! 🌧️',
      body: 'Jemuran sedang dilindungi dari hujan',
    );
  }
}