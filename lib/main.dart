import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/sensor_provider.dart';
import 'providers/control_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/dryer_provider.dart';
import 'providers/weight_provider.dart';
import 'providers/logs_provider.dart';
import 'services/smart_drying_service.dart';
import 'services/notification_service.dart';
import 'services/app_localizations.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/control_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/logs_screen.dart';
import 'screens/dryer_control_screen.dart';
import 'screens/weight_monitor_screen.dart';

// Global key untuk menampilkan SnackBar dari mana saja
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService().initialize();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  SmartDryingService? _smartDryingService;
  bool _isInitialized = false;
  final NotificationService _notificationService = NotificationService();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SensorProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => ControlProvider()..initialize()),
        ChangeNotifierProvider(
          create: (_) {
            final provider = SettingsProvider();
            // Hapus callback notification karena tidak diperlukan di SettingsProvider
            provider.initialize();
            return provider;
          },
        ),
        ChangeNotifierProvider(create: (_) => DryerProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => WeightProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => LogsProvider()),
        ProxyProvider3<WeightProvider, DryerProvider, SensorProvider, SmartDryingService>(
          update: (context, weight, dryer, sensor, previous) {
            if (previous != null && _isInitialized) return previous;
            final service = previous ?? SmartDryingService(
              weightProvider: weight,
              dryerProvider: dryer,
              sensorProvider: sensor,
            );
            if (!_isInitialized) {
              service.initialize();
              _smartDryingService = service;
              _isInitialized = true;
            }
            return service;
          },
          dispose: (_, service) => service.dispose(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return MaterialApp(
            title: 'Smart Jemuran',
            scaffoldMessengerKey: scaffoldMessengerKey,

            // ✅ LOCALIZATION SETUP - INI YANG MEMBUAT SELURUH APP MULTILINGUAL
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: [
              const Locale('en', 'US'),
              const Locale('id', 'ID'),
            ],
            locale: settingsProvider.currentLocale, // ✅ INI YANG MEMICU REBUILD

            theme: _buildLightTheme(),
            darkTheme: _buildDarkTheme(),
            themeMode: settingsProvider.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: SplashScreen(),
            routes: {
              '/home': (context) => HomeScreen(),
              '/control': (context) => ControlScreen(),
              '/settings': (context) => SettingsScreen(),
              '/logs': (context) => LogsScreen(),
              '/dryer': (context) => DryerControlScreen(),
              '/weight': (context) => WeightMonitorScreen(),
            },
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }

  void _showNotification(String title, String message, {String? type}) {
    _showSystemNotification(title, message, type: type);
    if (type == 'error' || type == 'warning' || type == 'success') {
      _showSnackBarNotification(title, message, type: type);
    }
  }

  void _showSystemNotification(String title, String message, {String? type}) {
    try {
      final id = DateTime.now().millisecondsSinceEpoch.remainder(100000);
      _notificationService.showNotification(id: id, title: title, body: message);
    } catch (e) {
      print('❌ Error showing system notification: $e');
    }
  }

  void _showSnackBarNotification(String title, String message, {String? type}) {
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) return;

    final Color backgroundColor;
    final IconData icon;

    switch (type) {
      case 'error':
        backgroundColor = Color(0xFFEF4444);
        icon = Icons.error_outline;
        break;
      case 'warning':
        backgroundColor = Color(0xFFF59E0B);
        icon = Icons.warning_amber;
        break;
      case 'success':
        backgroundColor = Color(0xFF10B981);
        icon = Icons.check_circle_outline;
        break;
      default:
        backgroundColor = Color(0xFF3B82F6);
        icon = Icons.info_outline;
        break;
    }

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(children: [
          Icon(icon, color: Colors.white, size: 24),
          SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
            SizedBox(height: 2),
            Text(message, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9))),
          ])),
        ]),
        backgroundColor: backgroundColor,
        duration: Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
        action: SnackBarAction(
            label: 'Tutup',
            textColor: Colors.white,
            onPressed: () => messenger.hideCurrentSnackBar()
        ),
      ),
    );
  }

  @override
  void dispose() {
    _smartDryingService?.dispose();
    super.dispose();
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      primarySwatch: Colors.blue,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: Color(0xFFF8FAFC),
      cardTheme: CardThemeData(elevation: 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), // ✅ FIX: CardTheme bukan CardThemeData
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        backgroundColor: Color(0xFF3B82F6),
        foregroundColor: Colors.white,
      )),
      appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1F2937),
          elevation: 0
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      primarySwatch: Colors.blue,
      fontFamily: 'Inter',
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Color(0xFF111827),
      cardTheme: CardThemeData(elevation: 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), // ✅ FIX: CardTheme bukan CardThemeData
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        backgroundColor: Color(0xFF3B82F6),
        foregroundColor: Colors.white,
      )),
      appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF1F2937),
          foregroundColor: Colors.white,
          elevation: 0
      ),
    );
  }
}