import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:async';

class ControlProvider with ChangeNotifier {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref('smartJemuran');
  StreamSubscription? _controlSubscription;
  StreamSubscription? _sensorSubscription;
  Timer? _scheduleTimer;

  bool _isOpen = false;
  String _lastCommand = '';
  DateTime? _lastCommandTime;
  bool _isLoading = false;
  String _lastSource = '';

  // Jadwal otomatis
  bool _autoOpenSchedule = false;
  bool _autoCloseSchedule = false;

  // 🆕 FIX: Track last execution time untuk prevent duplicate
  DateTime? _lastScheduleOpenTime;
  DateTime? _lastScheduleCloseTime;

  // Getters
  bool get isOpen => _isOpen;
  String get lastCommand => _lastCommand;
  DateTime? get lastCommandTime => _lastCommandTime;
  bool get isLoading => _isLoading;
  bool get autoOpenSchedule => _autoOpenSchedule;
  bool get autoCloseSchedule => _autoCloseSchedule;
  String get lastSource => _lastSource;

  /// Inisialisasi - TAMBAHKAN schedule checker
  Future<void> initialize() async {
    try {
      await _ensureFieldsExist();
      await _loadCurrentState();
      _startListening();
      _startSensorListener();
      _startScheduleChecker(); // 🆕 FIX: Pastikan ini dipanggil
      print('✅ Control Provider initialized');
    } catch (e) {
      print('❌ Error initializing control provider: $e');
    }
  }

  /// 🧱 Pastikan semua field ada di Firebase - TAMBAHKAN schedule fields
  Future<void> _ensureFieldsExist() async {
    final snapshot = await _databaseRef.child('control').get();
    if (!snapshot.exists) {
      await _databaseRef.child('control').set({
        'command': 'none',
        'jemuranStatus': false,
        'timestamp': DateTime.now().toIso8601String(),
        'source': 'system',
        'autoOpenSchedule': false, // 🆕 FIX: Tambah field
        'autoCloseSchedule': false, // 🆕 FIX: Tambah field
        'lastCommand': '',
      });
    } else {
      // 🆕 FIX: Ensure schedule fields exist
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      if (!data.containsKey('autoOpenSchedule')) {
        await _databaseRef.child('control/autoOpenSchedule').set(false);
      }
      if (!data.containsKey('autoCloseSchedule')) {
        await _databaseRef.child('control/autoCloseSchedule').set(false);
      }
    }

    final settingsSnapshot = await _databaseRef.child('settings').get();
    if (!settingsSnapshot.exists) {
      await _databaseRef.child('settings').set({
        'autoMode': false,
        'autoOpen': true,
        'rainThreshold': 20,
        'humidityThreshold': 80,
        'lightThreshold': 300,
      });
    } else {
      final settings = Map<String, dynamic>.from(settingsSnapshot.value as Map);
      if (!settings.containsKey('lightThreshold')) {
        await _databaseRef.child('settings/lightThreshold').set(300);
      }
      if (!settings.containsKey('autoOpen')) {
        await _databaseRef.child('settings/autoOpen').set(true);
      }
    }
  }

  /// 📥 Load current state from Firebase - TAMBAHKAN load schedule
  Future<void> _loadCurrentState() async {
    try {
      final snapshot = await _databaseRef.child('control').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);

        final newIsOpen = data['jemuranStatus'] ?? false;
        final newLastCommand = data['lastCommand'] ?? data['command'] ?? '';
        final newLastSource = data['source'] ?? '';
        final newAutoOpenSchedule = data['autoOpenSchedule'] ?? false;
        final newAutoCloseSchedule = data['autoCloseSchedule'] ?? false;

        print('📊 Firebase control data:');
        print('   - jemuranStatus: $newIsOpen (REAL STATE)');
        print('   - source: $newLastSource');
        print('   - command: $newLastCommand');

        // 🆕 FIX: SELALU sync dengan Firebase, jangan bandingkan dengan local state
        _isOpen = newIsOpen; // 🎯 PAKAI STATE DARI FIREBASE
        _lastCommand = newLastCommand;
        _lastSource = newLastSource;
        _autoOpenSchedule = newAutoOpenSchedule;
        _autoCloseSchedule = newAutoCloseSchedule;

        if (data.containsKey('timestamp')) {
          _lastCommandTime = DateTime.tryParse(data['timestamp'] ?? '');
        }

        print('🎯 SYNCED State from Firebase:');
        print('   - isOpen: $_isOpen');
        print('   - autoOpenSchedule: $_autoOpenSchedule');
        print('   - autoCloseSchedule: $_autoCloseSchedule');

        // 🆕 FIX: Setelah sync, check apakah perlu adjust status berdasarkan waktu
        _adjustStatusBasedOnTime();

        notifyListeners();

      }
    } catch (e) {
      print('❌ Error loading current state: $e');
    }
  }

  /// 🔁 Realtime listener untuk control - TAMBAHKAN schedule update
  void _startListening() {
      _controlSubscription?.cancel();
      _controlSubscription = _databaseRef.child('control').onValue.listen((event) {
        if (!event.snapshot.exists) return;

        final data = Map<String, dynamic>.from(event.snapshot.value as Map);

        print('📥 REAL-TIME Control update:');
        print('   - jemuranStatus: ${data['jemuranStatus']}');

        bool hasChanged = false;

        // 🆕 FIX: SELALU update status dari Firebase, no comparison
        if (data.containsKey('jemuranStatus')) {
          final newStatus = data['jemuranStatus'] as bool;
          if (newStatus != _isOpen) {
            _isOpen = newStatus;
            hasChanged = true;
            print('🎯 REAL-TIME Status: ${_isOpen ? "OPEN" : "CLOSED"}');
          }
        }

        // Update lainnya...
        if (data.containsKey('autoOpenSchedule')) {
          final newSchedule = data['autoOpenSchedule'] as bool;
          if (newSchedule != _autoOpenSchedule) {
            _autoOpenSchedule = newSchedule;
            hasChanged = true;
          }
        }

        if (data.containsKey('autoCloseSchedule')) {
          final newSchedule = data['autoCloseSchedule'] as bool;
          if (newSchedule != _autoCloseSchedule) {
            _autoCloseSchedule = newSchedule;
            hasChanged = true;
          }
        }

        if (data.containsKey('command') && data['command'] != 'none') {
          _lastCommand = data['command'] ?? '';
          _lastSource = data['source'] ?? '';
          _lastCommandTime = DateTime.tryParse(data['timestamp'] ?? '') ?? DateTime.now();
          hasChanged = true;
        }

        if (hasChanged) {
          _isLoading = false;
          notifyListeners();
        }

        // 🆕 FIX: Setiap kali ada update, check time-based correction
        _adjustStatusBasedOnTime();
      }, onError: (error) {
        print('❌ Control listener error: $error');
      });
    }

  /// 🌡️ Listen to sensor untuk trigger auto mode - TETAP SAMA
  void _startSensorListener() {
    _sensorSubscription?.cancel();
    _sensorSubscription = _databaseRef.child('sensorData').onValue.listen(
          (event) {
        if (!event.snapshot.exists) return;

        final sensorData = Map<String, dynamic>.from(event.snapshot.value as Map);
        _checkAutoMode(sensorData);
      },
      onError: (error) {
        print('❌ Sensor listener error: $error');
      },
    );
  }

  // 🆕 FIX: Start schedule checker untuk jam 6 AM dan 6 PM
  void _startScheduleChecker() {
    _scheduleTimer?.cancel();
    // Check every 1 minute
    _scheduleTimer = Timer.periodic(Duration(minutes: 1), (timer) {
      _checkSchedules();
    });
    print('⏰ Schedule checker started (checking every minute)');
  }
  void _adjustStatusBasedOnTime() {
    final now = DateTime.now();
    final currentHour = now.hour;

    print('🕐 Time-based status check: $currentHour:00');

    // Logic: 18:00-06:00 → HARUSNYA TERTUTUP, 06:00-18:00 → HARUSNYA TERBUKA
    final shouldBeOpen = currentHour >= 6 && currentHour < 18;

    print('   - Current hour: $currentHour');
    print('   - Should be open: $shouldBeOpen');
    print('   - Current status: $_isOpen');
    print('   - Auto schedules - Open: $_autoOpenSchedule, Close: $_autoCloseSchedule');

    // 🆕 Jika status tidak sesuai dengan waktu yang seharusnya, auto correct
    if (shouldBeOpen && !_isOpen && _autoOpenSchedule) {
      print('⚠️  STATUS CORRECTION: Should be OPEN but currently CLOSED');
      print('🔓 Auto correcting to OPEN state...');
      _scheduleOpenJemuran();
    } else if (!shouldBeOpen && _isOpen && _autoCloseSchedule) {
      print('⚠️  STATUS CORRECTION: Should be CLOSED but currently OPEN');
      print('🔒 Auto correcting to CLOSED state...');
      _scheduleCloseJemuran();
    } else {
      print('✅ Status is correct for current time');
    }
  }
  // 🆕 FIX: Check schedules for auto open/close at 6 AM and 6 PM
  /// 🔍 Check schedules - SOLUSI SIMPLE: Gunakan Firebase untuk tracking
  Future<void> _checkSchedules() async {
    try {
      final now = DateTime.now();
      final currentHour = now.hour;
      final currentMinute = now.minute;

      final currentTime = '${currentHour.toString().padLeft(2, '0')}:${currentMinute.toString().padLeft(2, '0')}';

      print('⏰ Schedule check: $currentTime');
      print('   - Current status: $_isOpen');

      // 🆕 FIX: Continuous time-based logic (bukan cuma di exact minute)
      final shouldBeOpen = currentHour >= 6 && currentHour < 18;

      // Auto Open: 06:00-17:59 → HARUS TERBUKA
      if (_autoOpenSchedule && shouldBeOpen && !_isOpen) {
        print('🌅 TIME-BASED OPEN: Current time $currentTime requires OPEN state');
        await _scheduleOpenJemuran();
      }
      // Auto Close: 18:00-05:59 → HARUS TERTUTUP
      else if (_autoCloseSchedule && !shouldBeOpen && _isOpen) {
        print('🌇 TIME-BASED CLOSE: Current time $currentTime requires CLOSED state');
        await _scheduleCloseJemuran();
      }
      // Exact time triggers (untuk logging)
      else if (_autoOpenSchedule && currentHour == 6 && currentMinute == 0) {
        print('🕕 6:00 AM SCHEDULE TRIGGER');
      }
      else if (_autoCloseSchedule && currentHour == 18 && currentMinute == 0) {
        print('🕕 6:00 PM SCHEDULE TRIGGER');
      }
      else {
        print('ℹ️ No schedule action needed');
      }

    } catch (e) {
      print('❌ Error checking schedules: $e');
    }
  }

  // 🆕 FIX: Schedule open jemuran
  Future<void> _scheduleOpenJemuran() async {
    print('🔓 Executing SCHEDULE OPEN...');

    try {
      await _databaseRef.child('control').update({
        'command': 'schedule_open',
        'jemuranStatus': true,
        'timestamp': DateTime.now().toIso8601String(),
        'source': 'schedule',
        'lastCommand': 'schedule_open',
        'reason': 'Auto open berdasarkan jadwal 06:00',
      });

      print('✅ Schedule open command sent - 6:00 AM');

      // 🆕 FIX: Update local state immediately
      _isOpen = true;
      _lastCommand = 'schedule_open';
      _lastSource = 'schedule';
      _lastCommandTime = DateTime.now();
      notifyListeners();

    } catch (e) {
      print('❌ Error schedule opening: $e');
    }
  }

  // 🆕 FIX: Schedule close jemuran
  Future<void> _scheduleCloseJemuran() async {
    print('🔒 Executing SCHEDULE CLOSE...');

    try {
      await _databaseRef.child('control').update({
        'command': 'schedule_close',
        'jemuranStatus': false,
        'timestamp': DateTime.now().toIso8601String(),
        'source': 'schedule',
        'lastCommand': 'schedule_close',
        'reason': 'Auto close berdasarkan jadwal 18:00',
      });

      print('✅ Schedule close command sent - 6:00 PM');

      // 🆕 FIX: Update local state immediately
      _isOpen = false;
      _lastCommand = 'schedule_close';
      _lastSource = 'schedule';
      _lastCommandTime = DateTime.now();
      notifyListeners();

    } catch (e) {
      print('❌ Error schedule closing: $e');
    }
  }

  /// 🟢 PERBAIKI: Jadwal Otomatis - TAMBAHKAN immediate check
  Future<void> setAutoOpenSchedule(bool value) async {
    final oldValue = _autoOpenSchedule;
    _autoOpenSchedule = value;
    notifyListeners();

    try {
      await _databaseRef.child('control').update({'autoOpenSchedule': value});
      print('✅ Auto open schedule: ${value ? "ON" : "OFF"}');

      // 🆕 FIX: Immediately check schedule after enabling
      if (value) {
        _checkSchedules();
      }
    } catch (e) {
      print('❌ Failed to update autoOpenSchedule: $e');
      _autoOpenSchedule = oldValue;
      notifyListeners();
    }
  }

  Future<void> setAutoCloseSchedule(bool value) async {
    final oldValue = _autoCloseSchedule;
    _autoCloseSchedule = value;
    notifyListeners();

    try {
      await _databaseRef.child('control').update({'autoCloseSchedule': value});
      print('✅ Auto close schedule: ${value ? "ON" : "OFF"}');

      // 🆕 FIX: Immediately check schedule after enabling
      if (value) {
        _checkSchedules();
      }
    } catch (e) {
      print('❌ Failed to update autoCloseSchedule: $e');
      _autoCloseSchedule = oldValue;
      notifyListeners();
    }
  }

  // 🆕 FIX: Test schedule manually (for debugging)
  Future<void> testSchedule() async {
    print('🧪 Testing schedule manually...');
    await _checkSchedules();
  }

  // 🆕 FIX: Force trigger schedule now
  Future<void> forceTriggerSchedule(String type) async {
    if (type == 'open' && !_isOpen) {
      print('🧪 FORCE OPEN SCHEDULE');
      await _scheduleOpenJemuran();
    } else if (type == 'close' && _isOpen) {
      print('🧪 FORCE CLOSE SCHEDULE');
      await _scheduleCloseJemuran();
    }
  }

  // 🔄 Manual refresh state - TETAP SAMA
  Future<void> refreshState() async {
    print('🔄 FORCE REFRESHING state from Firebase...');
    try {
      await _loadCurrentState();
      print('✅ Force refresh completed');
    } catch (e) {
      print('❌ Error force refreshing: $e');
    }
  }

  // 📊 Get status info - TETAP SAMA
  String getStatusText() {
    if (_lastSource == 'esp32' || _lastSource == 'auto') {
      return 'Otomatis ${_isOpen ? "dibuka" : "ditutup"}';
    } else if (_lastSource == 'flutter_app') {
      return 'Manual ${_isOpen ? "dibuka" : "ditutup"}';
    } else if (_lastSource == 'schedule') {
      return 'Jadwal ${_isOpen ? "dibuka" : "ditutup"}';
    }
    return _isOpen ? 'Terbuka' : 'Tertutup';
  }

  // 🧪 Force sync state (for debugging) - TETAP SAMA
  Future<void> forceSyncState() async {
    print('🔧 Force syncing state from Firebase...');
    await _loadCurrentState();
  }

  // 🔘 Manual Commands - TETAP SAMA
  Future<void> openJemuran() async {
    if (_isOpen) {
      print('⚠️ Jemuran already open');
      return;
    }
    print('👆 Manual OPEN command');
    await _sendCommand('open', true);
  }

  Future<void> closeJemuran() async {
    if (!_isOpen) {
      print('⚠️ Jemuran already closed');
      return;
    }
    print('👆 Manual CLOSE command');
    await _sendCommand('close', false);
  }

  Future<void> emergencyClose() async {
    print('🚨 EMERGENCY CLOSE');
    await _databaseRef.child('settings').update({'autoMode': false});
    await _sendCommand('emergency_close', false);
  }

  // 🔧 Kirim perintah manual - TETAP SAMA
  Future<void> _sendCommand(String command, bool newStatus) async {
    _isLoading = true;
    notifyListeners();

    try {
      print('📤 Sending command: $command');
      print('   - New status: ${newStatus ? "OPEN" : "CLOSED"}');

      await _databaseRef.child('control').update({
        'command': command,
        'jemuranStatus': newStatus,
        'timestamp': DateTime.now().toIso8601String(),
        'source': 'flutter_app',
        'lastCommand': command,
      });

      _isOpen = newStatus;
      _lastCommand = command;
      _lastCommandTime = DateTime.now();
      _lastSource = 'flutter_app';

      print('✅ Command sent successfully');

      await Future.delayed(Duration(milliseconds: 500));
      _isLoading = false;
      notifyListeners();

    } catch (e) {
      print('❌ Error sending command: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🤖 Check auto mode conditions - TETAP SAMA
  Future<void> _checkAutoMode(Map<String, dynamic> sensorData) async {
    try {
      final settingsSnapshot = await _databaseRef.child('settings').get();
      if (!settingsSnapshot.exists) return;

      final settings = Map<String, dynamic>.from(settingsSnapshot.value as Map);
      final autoMode = settings['autoMode'] ?? false;
      final autoOpen = settings['autoOpen'] ?? true;

      if (!autoMode) return;

      final rainThreshold = settings['rainThreshold'] ?? 20;
      final humidityThreshold = settings['humidityThreshold'] ?? 80;
      final lightThreshold = settings['lightThreshold'] ?? 300;

      final currentRain = (sensorData['rain'] ?? 0).toDouble();
      final currentHumidity = (sensorData['humidity'] ?? 0).toDouble();
      final currentLight = (sensorData['light'] ?? 1000).toDouble();

      print('🌡️ Sensor check:');
      print('   - Rain: $currentRain% (threshold: $rainThreshold%)');
      print('   - Humidity: $currentHumidity% (threshold: $humidityThreshold%)');
      print('   - Light: $currentLight lux (threshold: $lightThreshold lux)');
      print('   - Current status: ${_isOpen ? "OPEN" : "CLOSED"}');

      // Auto Close ketika semua kondisi BURUK
      bool shouldAutoClose = _isOpen &&
          currentRain >= rainThreshold &&
          currentHumidity >= humidityThreshold &&
          currentLight <= lightThreshold;

      // Auto Open ketika kondisi CUKUP BAIK
      bool shouldAutoOpen = !_isOpen &&
          autoOpen &&
          currentRain < 15 &&
          currentHumidity < 60 &&
          currentLight > 400;

      print('🔍 Auto Close Conditions:');
      print('   - Rain: ${currentRain >= rainThreshold} ($currentRain% >= $rainThreshold%)');
      print('   - Humidity: ${currentHumidity >= humidityThreshold} ($currentHumidity% >= $humidityThreshold%)');
      print('   - Light: ${currentLight <= lightThreshold} ($currentLight lux <= $lightThreshold lux)');
      print('   - ALL CLOSE CONDITIONS: $shouldAutoClose');

      print('🔍 Auto Open Conditions:');
      print('   - Rain: ${currentRain < 15} ($currentRain% < 15%)');
      print('   - Humidity: ${currentHumidity < 60} ($currentHumidity% < 60%)');
      print('   - Light: ${currentLight > 400} ($currentLight lux > 400 lux)');
      print('   - Auto Open Enabled: $autoOpen');
      print('   - ALL OPEN CONDITIONS: $shouldAutoOpen');

      if (shouldAutoClose) {
        print('⚠️ AUTO CLOSE triggered! Cuaca buruk terdeteksi');
        await _autoCloseJemuran('bad_weather_detected');
      } else if (shouldAutoOpen) {
        print('☀️ AUTO OPEN triggered! Cuaca cerah terdeteksi');
        await _autoOpenJemuran('good_weather_detected');
      }
    } catch (e) {
      print('❌ Error checking auto mode: $e');
    }
  }

  // 🚪 Auto close triggered by bad weather - TETAP SAMA
  Future<void> _autoCloseJemuran(String reason) async {
    if (!_isOpen) return;
    print('🔒 Executing auto close...');

    try {
      await _databaseRef.child('control').update({
        'command': 'close',
        'jemuranStatus': false,
        'timestamp': DateTime.now().toIso8601String(),
        'source': 'auto',
        'lastCommand': 'close',
        'autoReason': reason,
      });
      print('✅ Auto close command sent - Reason: $reason');
    } catch (e) {
      print('❌ Error auto closing: $e');
    }
  }

  // 🚪 Auto open triggered by good weather - TETAP SAMA
  Future<void> _autoOpenJemuran(String reason) async {
    if (_isOpen) return;
    print('🔓 Executing auto open...');

    try {
      await _databaseRef.child('control').update({
        'command': 'open',
        'jemuranStatus': true,
        'timestamp': DateTime.now().toIso8601String(),
        'source': 'auto',
        'lastCommand': 'open',
        'autoReason': reason,
      });
      print('✅ Auto open command sent - Reason: $reason');
    } catch (e) {
      print('❌ Error auto opening: $e');
    }
  }

  @override
  void dispose() {
    _controlSubscription?.cancel();
    _sensorSubscription?.cancel();
    _scheduleTimer?.cancel(); // 🆕 FIX: Jangan lupa cancel timer
    super.dispose();
  }
}