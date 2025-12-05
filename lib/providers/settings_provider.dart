import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class SettingsProvider with ChangeNotifier {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref('smartJemuran');
  SharedPreferences? _prefs;
  StreamSubscription? _settingsSubscription;
  StreamSubscription? _sensorSubscription;
  StreamSubscription? _controlSubscription;
  StreamSubscription? _connectionSubscription;

  // Settings utama
  bool _autoMode = true;
  bool _autoSchedule = false;
  int _rainThreshold = 20;
  int _humidityThreshold = 80;

  // UI Settings
  bool _darkMode = false;
  bool _pushNotifications = true;
  bool _rainNotifications = true;
  bool _systemNotifications = true;
  String _language = 'id';

  // Connection status
  bool _isEsp32Connected = false;
  DateTime? _lastConnectionUpdate;

  // Notification tracking - SIMPLIFIED
  bool _lastRainAlertShown = false;

  // Callbacks untuk UI notifications
  Function(String title, String message, {String? type})? _onShowNotification;

  // Getters
  bool get autoMode => _autoMode;
  bool get autoSchedule => _autoSchedule;
  int get rainThreshold => _rainThreshold;
  int get humidityThreshold => _humidityThreshold;
  bool get darkMode => _darkMode;
  bool get pushNotifications => _pushNotifications;
  bool get rainNotifications => _rainNotifications;
  bool get systemNotifications => _systemNotifications;
  String get language => _language;
  bool get isEsp32Connected => _isEsp32Connected;
  DateTime? get lastConnectionUpdate => _lastConnectionUpdate;

  Locale get currentLocale {
    return Locale(_language);
  }

  /// Initialize dengan callback untuk notifikasi
  Future<void> initialize({Function(String, String, {String? type})? onShowNotification}) async {
    try {
      _onShowNotification = onShowNotification;
      _prefs = await SharedPreferences.getInstance();
      _loadLocalSettings();
      _startListening();
      _startConnectionMonitoring();

      // Start notification listeners jika callback tersedia
      if (_onShowNotification != null) {
        _startNotificationListeners();
        print('✅ Settings Provider initialized with notifications');
      } else {
        print('⚠️ Settings Provider initialized WITHOUT notification callback');
      }
    } catch (e) {
      print('❌ Error initializing settings provider: $e');
    }
  }

  void _loadLocalSettings() {
    _darkMode = _prefs?.getBool('darkMode') ?? false;
    _pushNotifications = _prefs?.getBool('pushNotifications') ?? true;
    _rainNotifications = _prefs?.getBool('rainNotifications') ?? true;
    _systemNotifications = _prefs?.getBool('systemNotifications') ?? true;
    _language = _prefs?.getString('language') ?? 'id';
  }

  void _startListening() {
    _settingsSubscription = _databaseRef.child('settings').onValue.listen((event) {
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        bool changed = false;

        if (data['autoMode'] != null && data['autoMode'] != _autoMode) {
          _autoMode = data['autoMode'];
          changed = true;
        }
        if (data['autoSchedule'] != null && data['autoSchedule'] != _autoSchedule) {
          _autoSchedule = data['autoSchedule'];
          changed = true;
        }
        if (data['rainThreshold'] != null && data['rainThreshold'] != _rainThreshold) {
          _rainThreshold = data['rainThreshold'];
          changed = true;
        }
        if (data['humidityThreshold'] != null && data['humidityThreshold'] != _humidityThreshold) {
          _humidityThreshold = data['humidityThreshold'];
          changed = true;
        }

        if (changed) notifyListeners();
      }
    });
  }

  // Connection monitoring
  void _startConnectionMonitoring() {
    _connectionSubscription = _databaseRef.child('sensorData').onValue.listen((event) {
      final bool wasConnected = _isEsp32Connected;
      _isEsp32Connected = event.snapshot.exists;
      _lastConnectionUpdate = DateTime.now();

      if (_isEsp32Connected != wasConnected) {
        print('📡 Connection status changed: ${_isEsp32Connected ? "CONNECTED" : "DISCONNECTED"}');
        notifyListeners();

        // Notifikasi saat status berubah
        if (_systemNotifications) {
          if (_isEsp32Connected) {
            _showNotification(
              'ESP32 Terhubung ✅',
              'Perangkat ESP32 berhasil terhubung ke sistem',
              type: 'success',
            );
          } else {
            _showNotification(
              'ESP32 Terputus ❌',
              'Koneksi ke ESP32 terputus, periksa jaringan',
              type: 'error',
            );
          }
        }
      }
    }, onError: (error) {
      print('❌ Connection monitoring error: $error');
      _isEsp32Connected = false;
      _lastConnectionUpdate = DateTime.now();
      notifyListeners();
    });
  }

  // Manual connection check
  Future<bool> checkConnection() async {
    try {
      print('🔍 Manual connection check...');
      final snapshot = await _databaseRef.child('sensorData').get();
      _isEsp32Connected = snapshot.exists;
      _lastConnectionUpdate = DateTime.now();
      notifyListeners();

      print('📊 Manual check result: $_isEsp32Connected');
      return _isEsp32Connected;
    } catch (e) {
      print('❌ Manual connection check error: $e');
      _isEsp32Connected = false;
      _lastConnectionUpdate = DateTime.now();
      notifyListeners();
      return false;
    }
  }

  /// Listen untuk trigger notifikasi
  void _startNotificationListeners() {
    // Listen ke sensor data untuk rain notification
    _sensorSubscription = _databaseRef.child('sensorData').onValue.listen((event) {
      if (!_rainNotifications) return;

      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        final rain = (data['rain'] ?? 0).toDouble();

        // Trigger rain alert jika melebihi threshold
        if (rain >= _rainThreshold && !_lastRainAlertShown) {
          _showNotification(
            'Peringatan Hujan! ☔',
            'Sensor mendeteksi hujan ${rain.toStringAsFixed(0)}%. Jemuran akan ditutup otomatis.',
            type: 'warning',
          );
          _lastRainAlertShown = true;

          // Reset flag setelah 5 menit
          Future.delayed(Duration(minutes: 5), () {
            _lastRainAlertShown = false;
          });
        } else if (rain < _rainThreshold) {
          _lastRainAlertShown = false;
        }
      }
    });

    // Listen ke control untuk system notifications
    _controlSubscription = _databaseRef.child('control').onValue.listen((event) {
      if (!_systemNotifications && !_pushNotifications) return;

      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        final source = data['source'] as String?;
        final command = data['command'] as String?;

        // Notifikasi untuk auto mode actions
        if (source == 'auto' || source == 'esp32') {
          if (command == 'open') {
            _showNotification(
              'Jemuran Dibuka Otomatis',
              'Sistem mendeteksi cuaca cerah. Jemuran telah dibuka.',
              type: 'info',
            );
          } else if (command == 'close') {
            _showNotification(
              'Jemuran Ditutup Otomatis',
              'Sistem mendeteksi hujan atau kelembapan tinggi. Jemuran telah ditutup.',
              type: 'warning',
            );
          }
        }
      }
    });
  }

  /// ✅ SIMPLIFIED: Show notification - tanpa debounce logic
  void _showNotification(String title, String message, {String? type}) {
    print('🔔 SettingsProvider _showNotification:');
    print('   Title: $title');
    print('   Message: $message');
    print('   Type: $type');

    // ✅ SIMPLIFIED: Langsung panggil callback tanpa delay atau debounce
    if (_onShowNotification != null) {
      print('   ✅ Calling main.dart callback...');
      try {
        _onShowNotification!(title, message, type: type);
        print('   📤 Notification sent successfully');
      } catch (e) {
        print('   ❌ Error sending notification: $e');
      }
    } else {
      print('   ❌ No callback available - notification not shown');
    }
  }

  /// ✅ SIMPLIFIED: Test koneksi - tanpa reset debounce logic
  Future<void> testConnection() async {
    bool? testResult;

    try {
      print('🔌 Starting connection test...');

      // Show initial notification
      _showNotification(
        'Test Koneksi Dimulai',
        'Sedang menguji koneksi ke ESP32...',
        type: 'info',
      );

      // Tunggu sebentar untuk notifikasi pertama
      await Future.delayed(Duration(seconds: 1));

      // Test koneksi dengan timeout
      final snapshot = await _databaseRef.child('sensorData')
          .get()
          .timeout(Duration(seconds: 5));

      testResult = snapshot.exists;
      final data = snapshot.value;

      print('📊 Connection test result: $testResult');

      if (testResult && data != null) {
        final sensorData = Map<String, dynamic>.from(data as Map);
        final rain = sensorData['rain'] ?? 'N/A';
        final humidity = sensorData['humidity'] ?? 'N/A';
        final light = sensorData['light'] ?? 'N/A';

        _showNotification(
          'Test Koneksi Berhasil! ✅',
          'ESP32 terhubung sempurna!\n'
              'Data sensor terbaru:\n'
              '• Hujan: $rain%\n'
              '• Kelembapan: $humidity%\n'
              '• Cahaya: $light lux',
          type: 'success',
        );

      } else {
        _showNotification(
          'Test Koneksi Gagal ❌',
          'Tidak dapat terhubung ke ESP32.\n'
              'Periksa koneksi internet dan power ESP32.',
          type: 'error',
        );
      }

    } on TimeoutException {
      testResult = false;
      print('⏰ Connection test timeout');

      _showNotification(
        'Test Koneksi Timeout ⏰',
        'Tidak ada respon dari ESP32.\nPeriksa koneksi WiFi ESP32.',
        type: 'error',
      );
    } catch (e) {
      testResult = false;
      print('❌ Connection test error: $e');

      _showNotification(
        'Test Koneksi Error ❌',
        'Terjadi kesalahan: ${e.toString()}',
        type: 'error',
      );
    }

    // Update connection status
    _isEsp32Connected = testResult ?? false;
    _lastConnectionUpdate = DateTime.now();
    notifyListeners();

    print('🔧 Connection status updated to: $_isEsp32Connected');
  }

  // Method untuk manual trigger notification (testing)
  void testNotification() {
    _showNotification(
      'Test Notification ✅',
      'Ini adalah test notifikasi dari SettingsProvider',
      type: 'success',
    );
  }

  // Methods lainnya...
  Future<void> setAutoMode(bool value) async {
    _autoMode = value;
    notifyListeners();

    try {
      await _updateFirebaseSetting('autoMode', value);

      if (_systemNotifications) {
        _showNotification(
          'Mode Otomatis ${value ? "Diaktifkan" : "Dinonaktifkan"}',
          value
              ? 'Jemuran akan otomatis menutup saat hujan terdeteksi'
              : 'Kontrol manual sepenuhnya aktif',
          type: 'info',
        );
      }
    } catch (e) {
      print('⚠️ Gagal update Firebase: $e');
      _autoMode = !value;
      notifyListeners();
    }
  }

  Future<void> setAutoSchedule(bool value) async {
    _autoSchedule = value;
    notifyListeners();

    try {
      await _updateFirebaseSetting('autoSchedule', value);

      if (_systemNotifications) {
        _showNotification(
          'Jadwal Otomatis ${value ? "Diaktifkan" : "Dinonaktifkan"}',
          value
              ? 'Jemuran akan mengikuti jadwal yang ditentukan'
              : 'Jadwal otomatis dinonaktifkan',
          type: 'info',
        );
      }
    } catch (e) {
      print('⚠️ Gagal update Firebase: $e');
      _autoSchedule = !value;
      notifyListeners();
    }
  }

  Future<void> setRainThreshold(int value) async {
    _rainThreshold = value;
    notifyListeners();
    await _updateFirebaseSetting('rainThreshold', value);
  }

  Future<void> setHumidityThreshold(int value) async {
    _humidityThreshold = value;
    notifyListeners();
    await _updateFirebaseSetting('humidityThreshold', value);
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    await _prefs?.setBool('darkMode', value);
    notifyListeners();
  }

  Future<void> setPushNotifications(bool value) async {
    _pushNotifications = value;
    await _prefs?.setBool('pushNotifications', value);
    notifyListeners();

    _showNotification(
      'Push Notifications ${value ? "Enabled" : "Disabled"}',
      value
          ? 'Anda akan menerima notifikasi untuk semua event penting'
          : 'Push notifications dinonaktifkan',
      type: 'info',
    );
  }

  Future<void> setRainNotifications(bool value) async {
    _rainNotifications = value;
    await _prefs?.setBool('rainNotifications', value);
    notifyListeners();

    _showNotification(
      'Notifikasi Hujan ${value ? "Enabled" : "Disabled"}',
      value
          ? 'Anda akan diperingatkan saat sensor mendeteksi hujan'
          : 'Notifikasi hujan dinonaktifkan',
      type: 'info',
    );
  }

  Future<void> setSystemNotifications(bool value) async {
    _systemNotifications = value;
    await _prefs?.setBool('systemNotifications', value);
    notifyListeners();

    _showNotification(
      'Notifikasi Sistem ${value ? "Enabled" : "Disabled"}',
      value
          ? 'Anda akan menerima update status sistem'
          : 'Notifikasi sistem dinonaktifkan',
      type: 'info',
    );
  }

  Future<void> setLanguage(String value) async {
    _language = value;
    await _prefs?.setString('language', value);
    notifyListeners();
  }

  Future<void> _updateFirebaseSetting(String key, dynamic value) async {
    try {
      await _databaseRef.child('settings').update({key: value});
    } catch (e) {
      print('Error updating Firebase setting: $e');
    }
  }

  Future<void> resetToDefaults() async {
    _autoMode = true;
    _autoSchedule = false;
    _rainThreshold = 20;
    _humidityThreshold = 80;
    _darkMode = false;
    _pushNotifications = true;
    _rainNotifications = true;
    _systemNotifications = true;
    _language = 'id';

    try {
      // Reset Firebase settings
      await _databaseRef.child('settings').set({
        'autoMode': _autoMode,
        'autoSchedule': _autoSchedule,
        'rainThreshold': _rainThreshold,
        'humidityThreshold': _humidityThreshold,
      });

      // Reset local preferences
      await _prefs?.clear();
      await _prefs?.setBool('pushNotifications', _pushNotifications);
      await _prefs?.setBool('rainNotifications', _rainNotifications);
      await _prefs?.setBool('systemNotifications', _systemNotifications);
      await _prefs?.setString('language', _language);

      notifyListeners();

      _showNotification(
        'Sistem Direset ✅',
        'Semua pengaturan telah dikembalikan ke default',
        type: 'success',
      );
    } catch (e) {
      _showNotification(
        'Reset Gagal ❌',
        'Terjadi kesalahan saat reset: $e',
        type: 'error',
      );
    }
  }

  @override
  void dispose() {
    _settingsSubscription?.cancel();
    _sensorSubscription?.cancel();
    _controlSubscription?.cancel();
    _connectionSubscription?.cancel();
    super.dispose();
  }
}