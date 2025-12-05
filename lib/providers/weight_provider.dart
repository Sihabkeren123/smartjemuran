import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/weight_data.dart';
import '../services/firebase_service.dart';
import '../models/log_entry.dart';
import 'dart:async';

class WeightProvider with ChangeNotifier {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref('smartJemuran');
  StreamSubscription? _weightSubscription;
  StreamSubscription? _dryerSubscription;
  Timer? _monitoringTimer;

  // Weight data
  double _currentWeight = 0.0;
  double _initialWeight = 0.0;
  double _calibrationOffset = 0.0;
  WeightStatus _status = WeightStatus.monitoring;
  List<WeightData> _weightHistory = [];

  // Dryer sync state
  bool _isDryerActive = false;
  bool _dryerStartedByWeight = false;

  // Settings
  double _dryingThreshold = 0.2;
  bool _smartDryingEnabled = true;
  int _samplingInterval = 5;

  // Getters
  double get currentWeight => _currentWeight;
  double get initialWeight => _initialWeight;
  double get calibrationOffset => _calibrationOffset;
  WeightStatus get status => _status;
  List<WeightData> get weightHistory => _weightHistory;
  double get dryingThreshold => _dryingThreshold;
  bool get smartDryingEnabled => _smartDryingEnabled;
  int get samplingInterval => _samplingInterval;
  bool get isDryerActive => _isDryerActive;
  bool get dryerStartedByWeight => _dryerStartedByWeight;

  // Calculated properties
  double get weightLoss => _initialWeight > 0 ? _initialWeight - _currentWeight : 0.0;
  double get dryingProgress => _initialWeight > 0
      ? ((weightLoss / _initialWeight) * 100).clamp(0.0, 100.0)
      : 0.0;
  bool get isDryingComplete => dryingProgress >= (_dryingThreshold * 100);
  bool get isDryingActive => _status == WeightStatus.drying;
  double get targetWeight => _initialWeight * (1 - _dryingThreshold);

  Future<void> initialize() async {
    try {
      await _loadSettings();
      _startWeightListening();
      _startDryerListening();
      _startMonitoring();
      print('✅ Weight Provider initialized');
    } catch (e) {
      print('❌ Error initializing weight provider: $e');
    }
  }

  void _startWeightListening() {
    _weightSubscription?.cancel();
    _weightSubscription = _databaseRef.child('weightSensor').onValue.listen(
          (event) {
        if (event.snapshot.exists) {
          final data = event.snapshot.value;
          print('⚖️ Weight data received: $data');
          _updateWeightData(data);
        }
      },
      onError: (error) {
        print('❌ Weight data listener error: $error');
        _status = WeightStatus.error;
        notifyListeners();
      },
    );
  }

  void _startDryerListening() {
    _dryerSubscription?.cancel();
    _dryerSubscription = _databaseRef.child('dryer').onValue.listen(
          (event) {
        if (event.snapshot.exists) {
          final data = event.snapshot.value;
          if (data is Map) {
            final dryerData = Map<dynamic, dynamic>.from(data);
            _isDryerActive = dryerData['isActive'] ?? false;

            print('🔥 Dryer sync - Active: $_isDryerActive, Weight started: $_dryerStartedByWeight');

            if (!_isDryerActive && _dryerStartedByWeight) {
              print('🔄 Dryer stopped manually, resetting weight tracking');
              _resetWeightTrackingSilent();
            }
          }
        }
      },
      onError: (error) {
        print('❌ Dryer listener error in weight provider: $error');
      },
    );
  }

  void _updateWeightData(dynamic data) {
    try {
      if (data is Map) {
        final Map<dynamic, dynamic> weightData = data;

        final rawWeight = (weightData['weight'] ?? 0.0).toDouble();
        _currentWeight = (rawWeight - _calibrationOffset).clamp(0.0, double.infinity);

        if (weightData['isEmpty'] == true && _currentWeight < 0.1) {
          _calibrationOffset = rawWeight;
          _currentWeight = 0.0;
        }

        _updateStatus();
        _recordWeightHistory();
        notifyListeners();
      }
    } catch (e) {
      print('❌ Error updating weight data: $e');
    }
  }

  void _updateStatus() {
    if (_currentWeight <= 0.05) {
      if (_status == WeightStatus.drying) {
        _onDryingComplete();
      }
      _status = WeightStatus.monitoring;
      if (_initialWeight > 0) {
        _initialWeight = 0.0;
      }
      _dryerStartedByWeight = false;
    }
    else if (_initialWeight > 0 && isDryingComplete) {
      if (_status != WeightStatus.complete) {
        _onDryingComplete();
      }
      _status = WeightStatus.complete;
    }
    else if (_initialWeight > 0) {
      _status = WeightStatus.drying;

      if (_smartDryingEnabled && !_isDryerActive && !_dryerStartedByWeight) {
        print('🚀 Starting dryer via weight threshold');
        _startSmartDrying();
      }
    }
    else {
      _status = WeightStatus.monitoring;
    }
  }

  void _recordWeightHistory() {
    final weightData = WeightData(
      currentWeight: _currentWeight,
      initialWeight: _initialWeight,
      weightLoss: weightLoss,
      dryingProgress: dryingProgress,
      timestamp: DateTime.now(),
      status: _status,
    );

    _weightHistory.insert(0, weightData);
    if (_weightHistory.length > 288) {
      _weightHistory = _weightHistory.take(288).toList();
    }
  }

  void _startMonitoring() {
    _monitoringTimer?.cancel();
    _monitoringTimer = Timer.periodic(
      Duration(seconds: _samplingInterval),
          (timer) => _checkWeightChanges(),
    );
  }

  void _checkWeightChanges() {
    if (_weightHistory.length < 2) return;

    final current = _weightHistory[0];
    final previous = _weightHistory[1];
    final weightChange = current.currentWeight - previous.currentWeight;

    if (weightChange > 0.5 && _initialWeight == 0.0) {
      _onClothesAdded();
    }
  }

  Future<void> _startSmartDrying() async {
    if (_isDryerActive) {
      print('⚠️ Dryer already active, skipping start');
      return;
    }

    _initialWeight = _currentWeight;
    _status = WeightStatus.drying;
    _dryerStartedByWeight = true;

    print('🔥 Starting smart drying: $_initialWeight kg, target: ${(_dryingThreshold * 100)}%');

    await FirebaseService.addLog(LogEntry.controlAction(
      title: 'Smart Drying Started',
      message: 'Auto-drying started. Initial: ${_initialWeight.toStringAsFixed(2)}kg, Target: ${(_dryingThreshold * 100).toStringAsFixed(0)}% reduction',
      level: LogLevel.success,
      metadata: {
        'initialWeight': _initialWeight,
        'targetReduction': _dryingThreshold * 100,
        'trigger': 'weight_sensor',
      },
    ));

    await _sendDryerCommand('start_smart', {
      'initialWeight': _initialWeight,
      'targetReduction': _dryingThreshold * 100,
      'duration': 7200,
    });

    notifyListeners();
  }

  Future<void> _onClothesAdded() async {
    if (_initialWeight == 0.0 && _currentWeight > 0.5) {
      _initialWeight = _currentWeight;

      await FirebaseService.addLog(LogEntry.sensorReading(
        title: 'Clothes Detected',
        message: 'Initial weight: ${_initialWeight.toStringAsFixed(2)}kg',
        metadata: {
          'initialWeight': _initialWeight,
          'targetReduction': '${(_dryingThreshold * 100).toStringAsFixed(0)}%',
        },
      ));

      print('👕 Clothes detected: $_initialWeight kg');
      notifyListeners();
    }
  }

  Future<void> _onDryingComplete() async {
    print('✅ Drying complete via weight threshold');

    await FirebaseService.addLog(LogEntry.controlAction(
      title: 'Drying Complete',
      message: 'Clothes are dry! Weight reduced by ${dryingProgress.toStringAsFixed(1)}%',
      level: LogLevel.success,
      metadata: {
        'finalWeight': _currentWeight,
        'totalWeightLoss': weightLoss,
        'reductionPercentage': dryingProgress,
        'trigger': 'weight_sensor',
      },
    ));

    if (_dryerStartedByWeight) {
      await _sendDryerCommand('stop', {
        'reason': 'weight_threshold_reached',
        'finalWeight': _currentWeight,
        'reductionPercentage': dryingProgress,
      });
      _dryerStartedByWeight = false;
    }

    _status = WeightStatus.complete;
    notifyListeners();
  }

  void _resetWeightTrackingSilent() {
    _initialWeight = 0.0;
    _currentWeight = 0.0;
    _weightHistory.clear();
    _status = WeightStatus.monitoring;
    _dryerStartedByWeight = false;
    notifyListeners();
  }

  // Manual controls
  Future<void> calibrateScale() async {
    _status = WeightStatus.calibrating;
    notifyListeners();

    await _sendWeightCommand('calibrate');
    await Future.delayed(Duration(seconds: 2));

    _calibrationOffset = _currentWeight;
    _currentWeight = 0.0;
    _initialWeight = 0.0;
    _status = WeightStatus.monitoring;
    _dryerStartedByWeight = false;

    await FirebaseService.addLog(LogEntry.systemInfo(
      title: 'Scale Calibrated',
      message: 'Weight sensor calibrated successfully',
      metadata: {'calibrationOffset': _calibrationOffset},
    ));

    notifyListeners();
  }

  Future<void> resetWeightTracking() async {
    _initialWeight = 0.0;
    _currentWeight = 0.0;
    _weightHistory.clear();
    _status = WeightStatus.monitoring;
    _dryerStartedByWeight = false;

    await FirebaseService.addLog(LogEntry.systemInfo(
      title: 'Weight Reset',
      message: 'Weight tracking data has been reset',
    ));

    notifyListeners();
    await _updateWeightSettings();
  }

  // Settings
  Future<void> setDryingThreshold(double threshold) async {
    _dryingThreshold = threshold.clamp(0.1, 0.5);
    notifyListeners();
    await _updateWeightSettings();

    await FirebaseService.addLog(LogEntry.systemInfo(
      title: 'Threshold Updated',
      message: 'Drying threshold set to ${(_dryingThreshold * 100).toStringAsFixed(0)}%',
      metadata: {'thresholdPercentage': _dryingThreshold * 100},
    ));
  }

  Future<void> setSmartDryingEnabled(bool enabled) async {
    _smartDryingEnabled = enabled;
    notifyListeners();
    await _updateWeightSettings();

    await FirebaseService.addLog(LogEntry.systemInfo(
      title: 'Smart Drying ${enabled ? "Enabled" : "Disabled"}',
      message: 'Auto-drying based on weight is now ${enabled ? "active" : "inactive"}',
    ));
  }

  Future<void> setSamplingInterval(int seconds) async {
    _samplingInterval = seconds.clamp(1, 60);
    _monitoringTimer?.cancel();
    _startMonitoring();
    await _updateWeightSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final snapshot = await _databaseRef.child('weightSensor/settings').get();
      if (snapshot.exists) {
        final settings = Map<String, dynamic>.from(snapshot.value as Map);
        _dryingThreshold = (settings['dryingThreshold'] ?? _dryingThreshold).toDouble().clamp(0.1, 0.5);
        _smartDryingEnabled = settings['smartDryingEnabled'] ?? _smartDryingEnabled;
        _samplingInterval = settings['samplingInterval'] ?? _samplingInterval;
        _calibrationOffset = (settings['calibrationOffset'] ?? _calibrationOffset).toDouble();
      }
    } catch (e) {
      print('❌ Error loading weight settings: $e');
    }
  }

  Future<void> _updateWeightSettings() async {
    try {
      final settings = {
        'dryingThreshold': _dryingThreshold,
        'smartDryingEnabled': _smartDryingEnabled,
        'samplingInterval': _samplingInterval,
        'calibrationOffset': _calibrationOffset,
        'lastUpdated': DateTime.now().toIso8601String(),
      };

      await _databaseRef.child('weightSensor/settings').update(settings);
    } catch (e) {
      print('❌ Error updating weight settings: $e');
    }
  }

  Future<void> _sendWeightCommand(String command, [Map<String, dynamic>? params]) async {
    final commandData = {
      'command': command,
      'timestamp': DateTime.now().toIso8601String(),
      'params': params ?? {},
    };

    await _databaseRef.child('weightSensor/commands').update(commandData);
  }

  Future<void> _sendDryerCommand(String command, [Map<String, dynamic>? params]) async {
    print('🔥 Sending dryer command from weight sensor: $command');

    try {
      final commandData = {
        'action': command,
        'timestamp': DateTime.now().toIso8601String(),
        'trigger': 'weight_sensor',
        ...?params,
      };
      await _databaseRef.child('dryer/commands').update(commandData);

      if (command == 'start_smart') {
        await _databaseRef.child('dryer').update({
          'isActive': true,
          'mode': 'auto',
          'targetTemperature': 40,
          'remainingTime': params?['duration'] ?? 7200,
          'startTime': DateTime.now().toIso8601String(),
          'fanSpeed': 50,
          'isFanOn': true,
          'isHeaterOn': true,
          'powerConsumption': 1.5,
        });
      }
      else if (command == 'stop') {
        await _databaseRef.child('dryer').update({
          'isActive': false,
          'remainingTime': 0,
          'fanSpeed': 0,
          'isFanOn': false,
          'isHeaterOn': false,
          'powerConsumption': 0.0,
        });
      }

      print('✅ Dryer command sent and state updated: $command');
    } catch (e) {
      print('❌ Error sending dryer command: $e');
    }
  }

  @override
  void dispose() {
    _weightSubscription?.cancel();
    _dryerSubscription?.cancel();
    _monitoringTimer?.cancel();
    super.dispose();
  }
}