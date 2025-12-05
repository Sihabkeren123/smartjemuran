import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/dryer_data.dart';
import '../services/firebase_service.dart';
import '../models/log_entry.dart';
import 'dart:async';

class DryerProvider with ChangeNotifier {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref('smartJemuran');
  StreamSubscription? _dryerSubscription;
  StreamSubscription? _commandsSubscription;
  StreamSubscription? _settingsSubscription;
  Timer? _dryingTimer;

  // Dryer state
  bool _isActive = false;
  double _temperature = 25.0;
  int _fanSpeed = 0;
  Duration _remainingTime = Duration.zero;
  DryerMode _mode = DryerMode.auto;
  double _powerConsumption = 0.0;
  DateTime? _startTime;
  bool _isHeaterOn = false;
  bool _isFanOn = false;

  // Dryer settings
  int _targetTemperature = 40;
  Duration _dryingDuration = Duration(minutes: 120);
  bool _autoStart = true;
  bool _smartMode = true;
  bool _ecoMode = false;

  // Status
  bool _isLoading = false;
  String _lastError = '';
  bool _isConnected = false; // ✅ FIXED: Remove extra spaces

  // Getters
  bool get isActive => _isActive;
  double get temperature => _temperature;
  int get fanSpeed => _fanSpeed;
  Duration get remainingTime => _remainingTime;
  DryerMode get mode => _mode;
  double get powerConsumption => _powerConsumption;
  DateTime? get startTime => _startTime;
  bool get isHeaterOn => _isHeaterOn;
  bool get isFanOn => _isFanOn;
  int get targetTemperature => _targetTemperature;
  Duration get dryingDuration => _dryingDuration;
  bool get autoStart => _autoStart;
  bool get smartMode => _smartMode;
  bool get ecoMode => _ecoMode;
  bool get isLoading => _isLoading;
  String get lastError => _lastError;
  bool get isConnected => _isConnected;

  String get statusText {
    if (!_isActive) return 'Off';
    if (_remainingTime.inSeconds <= 0) return 'Complete';
    return 'Drying';
  }

  String get modeDisplayName => _mode.displayName;

  Future<void> initialize() async {
    try {
      print('🔥 Initializing Dryer Provider...');

      await _testFirebaseConnection();
      _startListening();
      _startCommandsListening();
      _startSettingsListening();
      await _loadSettings();

      print('✅ Dryer Provider initialized successfully');
      _isConnected = true;

    } catch (e) {
      _lastError = 'Initialization failed: $e';
      _isConnected = false;
      print('❌ Error initializing dryer provider: $e');
    }

    notifyListeners();
  }

  Future<void> _testFirebaseConnection() async {
    try {
      final snapshot = await _databaseRef.child('dryer').once();
      print('📡 Firebase connection test: ${snapshot.snapshot.exists ? "SUCCESS" : "NO DATA"}');
    } catch (e) {
      print('❌ Firebase connection failed: $e');
      throw e;
    }
  }

  void _startListening() {
    _dryerSubscription?.cancel();

    _dryerSubscription = _databaseRef.child('dryer').onValue.listen(
          (event) {
        print('📥 Dryer data received - exists: ${event.snapshot.exists}');

        if (event.snapshot.exists) {
          final data = event.snapshot.value;
          print('🔥 Raw dryer data: $data');
          _updateDryerData(data);
        } else {
          print('⚠️ No dryer data found in Firebase');
          _lastError = 'No dryer data available';
        }

        notifyListeners();
      },
      onError: (error) {
        _lastError = 'Connection error: $error';
        _isConnected = false;
        print('❌ Dryer data listener error: $error');
        notifyListeners();
      },
    );
  }

  void _startSettingsListening() {
    _settingsSubscription?.cancel();

    _settingsSubscription = _databaseRef.child('dryer/settings').onValue.listen(
          (event) {
        if (event.snapshot.exists) {
          final data = event.snapshot.value;
          print('⚙️ Dryer settings received: $data');
          _updateSettings(data);
        }
      },
      onError: (error) {
        print('❌ Dryer settings listener error: $error');
      },
    );
  }

  void _startCommandsListening() {
    _commandsSubscription?.cancel();

    _commandsSubscription = _databaseRef.child('dryer/commands').onValue.listen(
          (event) {
        if (event.snapshot.exists) {
          final data = event.snapshot.value;
          print('🎯 Dryer command received: $data');
          _handleDryerCommand(data);
        }
      },
      onError: (error) {
        print('❌ Dryer commands listener error: $error');
      },
    );
  }

  void _handleDryerCommand(dynamic data) {
    try {
      if (data is Map) {
        final Map<dynamic, dynamic> commandData = data;
        final String action = commandData['action']?.toString() ?? '';
        final String trigger = commandData['trigger']?.toString() ?? 'unknown';
        final timestamp = commandData['timestamp']?.toString();

        print('🎯 Processing dryer command: $action from $trigger');

        switch (action) {
          case 'start':
          // Handle start command from external source
            final durationSeconds = commandData['duration'] ?? _dryingDuration.inSeconds;
            final targetTemp = commandData['targetTemperature'] ?? _targetTemperature;
            final modeStr = commandData['mode']?.toString();

            DryerMode mode;
            try {
              mode = DryerMode.values.firstWhere(
                    (e) => e.toString().split('.').last == modeStr,
                orElse: () => DryerMode.auto,
              );
            } catch (e) {
              mode = DryerMode.auto;
            }

            _startDryingFromCommand(
              Duration(seconds: durationSeconds),
              targetTemp,
              mode,
              trigger,
            );
            break;

          case 'stop':
          case 'emergency_stop':
            _stopDryingFromCommand();
            break;

          case 'update_temperature':
            final newTemp = commandData['targetTemperature'];
            if (newTemp != null && newTemp >= 25 && newTemp <= 60) {
              _targetTemperature = newTemp;
              print('🎯 Temperature updated from command: $_targetTemperature°C');
              notifyListeners();
            }
            break;

          case 'update_settings':
            _updateSettings(commandData);
            break;

          default:
            print('⚠️ Unknown dryer command: $action');
        }

        // Clear the command after processing
        _clearCommand();
      }
    } catch (e) {
      print('❌ Error handling dryer command: $e');
      _lastError = 'Command processing error: $e';
      notifyListeners();
    }
  }

  Future<void> _clearCommand() async {
    try {
      await _databaseRef.child('dryer/commands').remove();
      print('🗑️ Dryer command cleared');
    } catch (e) {
      print('❌ Error clearing dryer command: $e');
    }
  }

  void _updateDryerData(dynamic data) {
    try {
      if (data is Map) {
        final Map<dynamic, dynamic> dryerData = data;

        // Update basic state
        _isActive = dryerData['isActive'] ?? false;
        _temperature = (dryerData['temperature'] ?? 25.0).toDouble();
        _fanSpeed = dryerData['fanSpeed'] ?? 0;

        // Handle remaining time
        final remainingSeconds = dryerData['remainingTime'] ?? 0;
        _remainingTime = Duration(seconds: remainingSeconds);

        // Handle mode
        final modeStr = dryerData['mode']?.toString();
        if (modeStr != null) {
          try {
            _mode = DryerMode.values.firstWhere(
                  (e) => e.toString().split('.').last == modeStr,
              orElse: () => DryerMode.auto,
            );
          } catch (e) {
            print('⚠️ Error parsing dryer mode: $e');
            _mode = DryerMode.auto;
          }
        }

        _powerConsumption = (dryerData['powerConsumption'] ?? 0.0).toDouble();
        _isHeaterOn = dryerData['isHeaterOn'] ?? false;
        _isFanOn = dryerData['isFanOn'] ?? false;

        // 🆕 DEBUG: Target temperature dari root
        final rootTargetTemp = dryerData['targetTemperature'];
        if (rootTargetTemp != null) {
          _targetTemperature = rootTargetTemp;
          print('🎯 Target temperature from root: $_targetTemperature°C');
        }

        // Handle start time
        final startTimeStr = dryerData['startTime'];
        if (startTimeStr != null && startTimeStr != 'null') {
          try {
            _startTime = DateTime.parse(startTimeStr);
          } catch (e) {
            print('⚠️ Error parsing start time: $e');
            _startTime = null;
          }
        } else {
          _startTime = null;
        }

        _isConnected = true;
        _lastError = '';

        print('🔄 Dryer state updated:');
        print('   Active: $_isActive, Current Temp: $_temperature°C');
        print('   Target Temp: $_targetTemperature°C, Fan: $_fanSpeed%');
        print('   Time left: ${_remainingTime.inMinutes}min, Mode: ${_mode.name}');

      } else {
        print('⚠️ Dryer data is not a Map: $data');
        _lastError = 'Invalid data format';
      }
    } catch (e) {
      print('❌ Error updating dryer data: $e');
      _lastError = 'Data parsing error: $e';
    }
  }

  void _updateSettings(dynamic data) {
    try {
      if (data is Map) {
        final Map<dynamic, dynamic> settings = data;

        final newTargetTemp = settings['targetTemperature'];
        if (newTargetTemp != null) {
          _targetTemperature = newTargetTemp;
          print('🎯 Target temperature updated from settings: $_targetTemperature°C');
        }

        final modeStr = settings['mode']?.toString();
        if (modeStr != null) {
          try {
            _mode = DryerMode.values.firstWhere(
                  (e) => e.toString().split('.').last == modeStr,
              orElse: () => DryerMode.auto,
            );
          } catch (e) {
            print('⚠️ Error parsing mode from settings: $e');
          }
        }

        final durationMinutes = settings['dryingDuration'];
        if (durationMinutes != null) {
          _dryingDuration = Duration(minutes: durationMinutes);
        }

        notifyListeners();
      }
    } catch (e) {
      print('❌ Error updating settings: $e');
    }
  }

  // 🆕 DEBUG: Method untuk set target temperature dengan logging detail
  Future<void> setTargetTemperature(int temperature) async {
    try {
      print('🎯 setTargetTemperature CALLED with: $temperature°C');

      // Validasi input
      if (temperature < 25 || temperature > 60) {
        _lastError = 'Temperature must be between 25-60°C';
        print('❌ Invalid temperature: $temperature');
        notifyListeners();
        return;
      }

      // Update lokal
      _targetTemperature = temperature;
      print('✅ Local target temperature updated to: $_targetTemperature°C');

      // Update di Firebase SETTINGS
      await _updateDryerSettings();

      // 🆕 Juga update di ROOT dryer untuk sinkronisasi real-time
      await _databaseRef.child('dryer').update({
        'targetTemperature': _targetTemperature,
      });
      print('✅ Root dryer target temperature updated to: $_targetTemperature°C');

      // Jika dryer sedang aktif, kirim command untuk update real-time
      if (_isActive) {
        await _sendDryerCommand('update_temperature', {
          'targetTemperature': _targetTemperature,
        });
        print('✅ Temperature update command sent to active dryer');
      }

      _lastError = '';
      print('🎯 Target temperature successfully set to: $_targetTemperature°C');

      notifyListeners();

    } catch (e) {
      _lastError = 'Failed to set temperature: $e';
      print('❌ Error setting target temperature: $e');
      notifyListeners();
    }
  }

  // 🆕 UPDATED: Control methods dengan DUAL SYSTEM (commands + direct control)
  Future<void> startDrying({
    DryerMode? mode,
    Duration? duration,
    int? temperature,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final dryerMode = mode ?? _mode;
      final dryingTime = duration ?? _dryingDuration;
      final targetTemp = temperature ?? _targetTemperature;

      // Validasi
      if (dryingTime.inMinutes < 1 || dryingTime.inMinutes > 480) {
        _lastError = 'Duration must be between 1-480 minutes';
        _isLoading = false;
        notifyListeners();
        return;
      }

      if (targetTemp < 25 || targetTemp > 60) {
        _lastError = 'Temperature must be between 25-60°C';
        _isLoading = false;
        notifyListeners();
        return;
      }

      print('🚀 Starting dryer: ${dryerMode.name} mode, ${dryingTime.inMinutes} min, $targetTemp°C');

      // Update target temperature lokal
      _targetTemperature = targetTemp;

      // 🆕 OPTION 1: Direct control ke Firebase (LEBIH RELIABLE)
      try {
        await _databaseRef.child('dryer').update({
          'isActive': true,
          'manualOverride': true,
          'targetTemperature': _targetTemperature,
          'mode': dryerMode.toString().split('.').last,
          'remainingTime': dryingTime.inSeconds,
          'lastUpdate': DateTime.now().toIso8601String(),
        });
        print('✅ Dryer started via DIRECT CONTROL');
      } catch (e) {
        print('⚠️ Direct control failed, trying commands: $e');

        // 🆕 OPTION 2: Fallback ke commands system
        await _sendDryerCommand('start', {
          'mode': dryerMode.toString().split('.').last,
          'duration': dryingTime.inSeconds,
          'targetTemperature': targetTemp,
          'timestamp': DateTime.now().toIso8601String(),
          'trigger': 'manual',
        });
        print('✅ Dryer start command sent as fallback');
      }

      // Update local state
      _isActive = true;
      _startTime = DateTime.now();
      _remainingTime = dryingTime;
      _mode = dryerMode;

      // Start local timer
      _startDryingTimer();

      // Log activity
      await _addLog(
        'Dryer Started',
        'Dryer activated in ${dryerMode.displayName} mode for ${dryingTime.inMinutes} minutes at $targetTemp°C',
        LogLevel.success,
        {
          'mode': dryerMode.name,
          'duration': dryingTime.inMinutes,
          'targetTemp': targetTemp,
          'source': 'manual',
        },
      );

      print('✅ Dryer start sequence completed');

    } catch (e) {
      _lastError = 'Failed to start dryer: $e';
      print('❌ Error starting dryer: $e');

      await _addLog(
        'Dryer Start Failed',
        'Failed to start dryer: $e',
        LogLevel.error,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🆕 UPDATED: Stop drying dengan DUAL SYSTEM
  Future<void> stopDrying() async {
    try {
      _isLoading = true;
      notifyListeners();

      print('🛑 Stopping dryer...');

      // 🆕 OPTION 1: Direct control ke Firebase
      try {
        await _databaseRef.child('dryer').update({
          'isActive': false,
          'manualOverride': false,
          'remainingTime': 0,
          'lastUpdate': DateTime.now().toIso8601String(),
        });
        print('✅ Dryer stopped via DIRECT CONTROL');
      } catch (e) {
        print('⚠️ Direct control failed, trying commands: $e');

        // 🆕 OPTION 2: Fallback ke commands system
        await _sendDryerCommand('stop', {
          'timestamp': DateTime.now().toIso8601String(),
          'trigger': 'manual',
        });
        print('✅ Dryer stop command sent as fallback');
      }

      _stopDryingFromCommand();

      print('✅ Dryer stop sequence completed');

    } catch (e) {
      _lastError = 'Failed to stop dryer: $e';
      print('❌ Error stopping dryer: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🆕 UPDATED: Emergency stop dengan DUAL SYSTEM
  Future<void> emergencyStop() async {
    try {
      _isLoading = true;
      notifyListeners();

      print('🚨 Emergency stopping dryer...');

      // 🆕 OPTION 1: Direct control ke Firebase
      try {
        await _databaseRef.child('dryer').update({
          'isActive': false,
          'manualOverride': false,
          'remainingTime': 0,
          'lastUpdate': DateTime.now().toIso8601String(),
        });
        print('✅ Emergency stop via DIRECT CONTROL');
      } catch (e) {
        print('⚠️ Direct control failed, trying commands: $e');

        await _sendDryerCommand('emergency_stop', {
          'timestamp': DateTime.now().toIso8601String(),
          'trigger': 'manual',
        });
        print('✅ Emergency stop command sent as fallback');
      }

      _stopDryingFromCommand();

      await _addLog(
        'Emergency Stop',
        'Dryer emergency stop activated',
        LogLevel.error,
      );

      print('✅ Emergency stop executed');

    } catch (e) {
      _lastError = 'Emergency stop failed: $e';
      print('❌ Error in emergency stop: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _startDryingFromCommand(Duration duration, int temperature, DryerMode mode, String trigger) {
    try {
      print('🔥 Starting dryer from command: ${duration.inMinutes}min, $temperature°C, $mode from $trigger');

      _isActive = true;
      _startTime = DateTime.now();
      _remainingTime = duration;
      _mode = mode;
      _targetTemperature = temperature;

      _startDryingTimer();

      _addLog(
        'Dryer Started Automatically',
        'Dryer activated by $trigger for ${duration.inMinutes} minutes at $temperature°C',
        LogLevel.success,
        {
          'mode': mode.name,
          'duration': duration.inMinutes,
          'targetTemp': temperature,
          'trigger': trigger,
          'source': 'auto',
        },
      );

      notifyListeners();
      print('✅ Dryer started from command successfully');

    } catch (e) {
      print('❌ Error starting dryer from command: $e');
    }
  }

  void _stopDryingFromCommand() {
    try {
      _isActive = false;
      _remainingTime = Duration.zero;
      _dryingTimer?.cancel();
      _startTime = null;

      _addLog(
        'Dryer Stopped',
        'Dryer stopped',
        LogLevel.info,
        {
          'source': 'command',
        },
      );

      notifyListeners();
      print('✅ Dryer stopped from command');

    } catch (e) {
      print('❌ Error stopping dryer from command: $e');
    }
  }

  // Settings methods
  Future<void> setDryerMode(DryerMode mode) async {
    _mode = mode;
    _targetTemperature = mode.defaultTemperature;
    await _updateDryerSettings();
    notifyListeners();
  }

  Future<void> setDryingDuration(Duration duration) async {
    if (duration.inMinutes >= 1 && duration.inMinutes <= 480) {
      _dryingDuration = duration;
      await _updateDryerSettings();
      notifyListeners();
      print('✅ Duration set to ${duration.inMinutes} minutes');
    } else {
      print('❌ Duration must be between 1-480 minutes');
    }
  }

  Future<void> setDryingDurationMinutes(int minutes) async {
    await setDryingDuration(Duration(minutes: minutes));
  }

  // Private methods
  Future<void> _sendDryerCommand(String command, [Map<String, dynamic>? params]) async {
    try {
      await _databaseRef.child('dryer/commands').update({
        'action': command,
        'timestamp': DateTime.now().toIso8601String(),
        ...?params,
      });
      print('📤 Dryer command sent: $command');
    } catch (e) {
      print('❌ Error sending dryer command: $e');
      throw e;
    }
  }

  Future<void> _updateDryerSettings() async {
    try {
      final settings = {
        'mode': _mode.toString().split('.').last,
        'targetTemperature': _targetTemperature,
        'dryingDuration': _dryingDuration.inMinutes,
        'autoStart': _autoStart,
        'smartMode': _smartMode,
        'ecoMode': _ecoMode,
        'lastUpdated': DateTime.now().toIso8601String(),
      };

      await _databaseRef.child('dryer/settings').update(settings);
      print('💾 Dryer settings updated - Target Temp: $_targetTemperature°C');
    } catch (e) {
      print('❌ Error updating dryer settings: $e');
    }
  }

  Future<void> _loadSettings() async {
    try {
      final snapshot = await _databaseRef.child('dryer/settings').get();
      if (snapshot.exists) {
        final settings = Map<String, dynamic>.from(snapshot.value as Map);

        _mode = DryerMode.values.firstWhere(
              (e) => e.toString().split('.').last == settings['mode'],
          orElse: () => DryerMode.auto,
        );

        _targetTemperature = settings['targetTemperature'] ?? 40;

        int minutes = settings['dryingDuration'] ?? 120;
        _dryingDuration = Duration(minutes: minutes);

        _autoStart = settings['autoStart'] ?? true;
        _smartMode = settings['smartMode'] ?? true;
        _ecoMode = settings['ecoMode'] ?? false;

        print('📁 Dryer settings loaded: ${_mode.name}, ${_dryingDuration.inMinutes}min, $_targetTemperature°C');
      }
    } catch (e) {
      print('❌ Error loading dryer settings: $e');
    }
  }

  void _startDryingTimer() {
    _dryingTimer?.cancel();
    _dryingTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 0) {
        _remainingTime = Duration(seconds: _remainingTime.inSeconds - 1);

        if (_remainingTime.inSeconds % 10 == 0) {
          notifyListeners();
        }
      } else {
        timer.cancel();
        _onDryingComplete();
      }
    });
  }

  Future<void> _onDryingComplete() async {
    try {
      _isActive = false;
      _remainingTime = Duration.zero;
      _startTime = null;

      await _addLog(
        'Drying Complete',
        'Automatic drying cycle completed successfully',
        LogLevel.success,
        {
          'mode': _mode.name,
          'duration': _dryingDuration.inMinutes,
          'finalTemp': _temperature,
        },
      );

      print('✅ Drying cycle completed automatically');

    } catch (e) {
      print('❌ Error in drying completion: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> _addLog(String title, String message, LogLevel level, [Map<String, dynamic>? metadata]) async {
    try {
      await FirebaseService.addLog(LogEntry.controlAction(
        title: title,
        message: message,
        level: level,
        metadata: metadata,
      ));
    } catch (e) {
      print('❌ Error adding log: $e');
    }
  }

  @override
  void dispose() {
    print('♻️ Disposing Dryer Provider...');
    _dryerSubscription?.cancel();
    _commandsSubscription?.cancel();
    _settingsSubscription?.cancel();
    _dryingTimer?.cancel();
    super.dispose();
  }
}