import 'package:firebase_database/firebase_database.dart';
import '../providers/weight_provider.dart';
import '../providers/dryer_provider.dart';
import '../providers/sensor_provider.dart';
import '../models/dryer_data.dart';
import 'dart:async';

class SmartDryingService {
  final WeightProvider weightProvider;
  final DryerProvider dryerProvider;
  final SensorProvider sensorProvider;
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref('smartJemuran');

  StreamSubscription? _controlListener;
  StreamSubscription? _weightListener;
  Timer? _checkTimer;

  bool _autoStartEnabled = true;
  bool _isMonitoring = false;

  SmartDryingService({
    required this.weightProvider,
    required this.dryerProvider,
    required this.sensorProvider,
  });

  Future<void> initialize() async {
    print('🧠 Smart Drying Service initialized');

    _controlListener = _databaseRef.child('control/jemuranStatus').onValue.listen((event) {
      if (event.snapshot.exists) {
        final isOpen = event.snapshot.value as bool;
        if (!isOpen) {
          _onJemuranClosed();
        }
      }
    });

    _weightListener = _databaseRef.child('weightSensor/weight').onValue.listen((event) {
      if (event.snapshot.exists && _isMonitoring) {
        final currentWeight = (event.snapshot.value as num).toDouble();
        _checkDryingProgress(currentWeight);
      }
    });

    _checkTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (_isMonitoring) {
        _performPeriodicCheck();
      }
    });
  }

  Future<void> _onJemuranClosed() async {
    print('🔍 Jemuran closed, checking drying needs...');

    await Future.delayed(Duration(seconds: 2));

    final currentWeight = weightProvider.currentWeight;
    final initialWeight = weightProvider.initialWeight;
    final targetWeight = weightProvider.targetWeight;
    final dryingProgress = weightProvider.dryingProgress;

    print('Weight status:');
    print('  Current: ${currentWeight.toStringAsFixed(2)} kg');
    print('  Initial: ${initialWeight.toStringAsFixed(2)} kg');
    print('  Target: ${targetWeight.toStringAsFixed(2)} kg');
    print('  Progress: ${dryingProgress.toStringAsFixed(1)}%');

    if (!_autoStartEnabled) {
      print('❌ Auto start disabled');
      return;
    }

    if (dryerProvider.isActive) {
      print('ℹ️ Dryer already active');
      return;
    }

    if (currentWeight < 0.5) {
      print('ℹ️ No clothes detected (weight < 0.5kg)');
      return;
    }

    if (initialWeight <= 0) {
      print('⚠️ Initial weight not set, waiting for auto-detection...');
      return;
    }

    if (weightProvider.isDryingComplete) {
      print('✅ Clothes already dry! (${dryingProgress.toStringAsFixed(1)}% reduction achieved)');
      return;
    }

    final remainingMoisture = 100 - dryingProgress;
    print('💧 Remaining moisture: ${remainingMoisture.toStringAsFixed(1)}%');

    DryerMode mode;
    int durationMinutes;

    if (remainingMoisture > 80) {
      mode = DryerMode.intensive;
      durationMinutes = 180;
      print('🔥 Very wet → Intensive mode');
    } else if (remainingMoisture > 60) {
      mode = DryerMode.normal;
      durationMinutes = 120;
      print('🔥 Medium wet → Normal mode');
    } else if (remainingMoisture > 40) {
      mode = DryerMode.gentle;
      durationMinutes = 90;
      print('🔥 Slightly wet → Gentle mode');
    } else {
      mode = DryerMode.gentle;
      durationMinutes = 60;
      print('🔥 Almost dry → Quick finish');
    }

    if (currentWeight > 3.0) {
      durationMinutes = (durationMinutes * 1.3).toInt();
      print('📊 Heavy load detected, duration extended to $durationMinutes min');
    } else if (currentWeight > 2.0) {
      durationMinutes = (durationMinutes * 1.15).toInt();
      print('📊 Medium load, duration extended to $durationMinutes min');
    }

    final humidity = sensorProvider.humidity;
    if (humidity > 80) {
      durationMinutes = (durationMinutes * 1.25).toInt();
      print('💧 High humidity (${humidity.toStringAsFixed(0)}%), duration extended to $durationMinutes min');
    } else if (humidity > 70) {
      durationMinutes = (durationMinutes * 1.15).toInt();
      print('💧 Medium humidity (${humidity.toStringAsFixed(0)}%), duration adjusted to $durationMinutes min');
    }

    print('🎯 Starting auto drying:');
    print('   Mode: ${mode.displayName}');
    print('   Duration: $durationMinutes minutes');
    print('   Target temp: ${mode.defaultTemperature}°C');
    print('   Drying threshold: ${(weightProvider.dryingThreshold * 100).toStringAsFixed(0)}%');

    // PERBAIKAN: Update state Firebase langsung + start via provider
    try {
      // Update Firebase state dulu
      await _databaseRef.child('dryer').update({
        'isActive': true,
        'mode': mode.name,
        'targetTemperature': mode.defaultTemperature,
        'remainingTime': durationMinutes * 60,
        'startTime': DateTime.now().toIso8601String(),
        'fanSpeed': 50,
        'isFanOn': true,
        'isHeaterOn': true,
        'powerConsumption': 1.5,
        'temperature': mode.defaultTemperature.toDouble(),
      });

      print('✅ Firebase dryer state updated');

      // Lalu trigger dryer provider
      await dryerProvider.startDrying(
        mode: mode,
        duration: Duration(minutes: durationMinutes),
        temperature: mode.defaultTemperature,
      );

      _isMonitoring = true;
      print('✅ Dryer started successfully');

      // Log to Firebase
      await _databaseRef.child('logs').push().set({
        'title': 'Auto Drying Started',
        'message': 'Weight-based drying activated. Target: ${(weightProvider.dryingThreshold * 100).toStringAsFixed(0)}% reduction',
        'level': 'success',
        'category': 'dryer',
        'timestamp': DateTime.now().toIso8601String(),
        'details': {
          'currentWeight': currentWeight,
          'initialWeight': initialWeight,
          'targetWeight': targetWeight,
          'remainingMoisture': remainingMoisture,
          'dryingProgress': dryingProgress,
          'mode': mode.name,
          'durationMinutes': durationMinutes,
          'threshold': weightProvider.dryingThreshold * 100,
          'trigger': 'jemuran_closed',
        },
      });
    } catch (e) {
      print('❌ Error starting dryer: $e');
    }
  }

  Future<void> _checkDryingProgress(double currentWeight) async {
    if (weightProvider.isDryingComplete) {
      print('✅ Drying threshold reached! Progress: ${weightProvider.dryingProgress.toStringAsFixed(1)}%');
      print('   Current: ${currentWeight.toStringAsFixed(2)} kg');
      print('   Target: ${weightProvider.targetWeight.toStringAsFixed(2)} kg');

      // Update Firebase state
      await _databaseRef.child('dryer').update({
        'isActive': false,
        'remainingTime': 0,
        'fanSpeed': 0,
        'isFanOn': false,
        'isHeaterOn': false,
        'powerConsumption': 0.0,
      });

      await dryerProvider.stopDrying();
      _isMonitoring = false;

      await _databaseRef.child('logs').push().set({
        'title': 'Drying Complete',
        'message': 'Target weight reduction reached (${weightProvider.dryingProgress.toStringAsFixed(1)}%), clothes are dry',
        'level': 'success',
        'category': 'dryer',
        'timestamp': DateTime.now().toIso8601String(),
        'details': {
          'finalWeight': currentWeight,
          'initialWeight': weightProvider.initialWeight,
          'targetWeight': weightProvider.targetWeight,
          'weightLoss': weightProvider.weightLoss,
          'reductionPercentage': weightProvider.dryingProgress,
          'threshold': weightProvider.dryingThreshold * 100,
          'dryingTime': dryerProvider.startTime != null
              ? DateTime.now().difference(dryerProvider.startTime!).inMinutes
              : 0,
        },
      });
    } else {
      final progress = weightProvider.dryingProgress;
      final progressInt = progress.toInt();

      if (progressInt % 10 == 0 && progressInt > 0) {
        print('📊 Drying progress: ${progressInt}%');
      }
    }
  }

  Future<void> _performPeriodicCheck() async {
    if (!dryerProvider.isActive) {
      _isMonitoring = false;
      return;
    }

    final currentWeight = weightProvider.currentWeight;
    final progress = weightProvider.dryingProgress;

    print('⏱️ Periodic check - Progress: ${progress.toStringAsFixed(1)}%');

    if (weightProvider.weightHistory.length >= 6) {
      final recent = weightProvider.weightHistory.take(6).toList();
      final weightChange = recent.first.currentWeight - recent.last.currentWeight;
      final timeSpan = recent.first.timestamp.difference(recent.last.timestamp).inMinutes;

      if (timeSpan >= 30 && weightChange < 0.1) {
        print('⚠️ Low drying efficiency: Only ${(weightChange * 1000).toStringAsFixed(0)}g in $timeSpan minutes');

        await _databaseRef.child('logs').push().set({
          'title': 'Low Drying Efficiency',
          'message': 'Weight reduction is slower than expected. Check dryer performance.',
          'level': 'warning',
          'category': 'dryer',
          'timestamp': DateTime.now().toIso8601String(),
          'details': {
            'weightChange': weightChange,
            'timeSpan': timeSpan,
            'currentProgress': progress,
          },
        });
      }
    }

    if (progress > 85 && dryerProvider.mode == DryerMode.intensive) {
      print('💡 Suggestion: Almost dry, could switch to gentle mode for energy saving');
    }

    if (dryerProvider.startTime != null) {
      final dryingDuration = DateTime.now().difference(dryerProvider.startTime!);
      if (dryingDuration.inHours >= 4 && progress < 80) {
        print('⚠️ Drying taking longer than expected');

        await _databaseRef.child('logs').push().set({
          'title': 'Extended Drying Time',
          'message': 'Drying has been running for ${dryingDuration.inHours} hours but only ${progress.toStringAsFixed(0)}% complete',
          'level': 'warning',
          'category': 'dryer',
          'timestamp': DateTime.now().toIso8601String(),
        });
      }
    }
  }

  void setAutoStartEnabled(bool enabled) {
    _autoStartEnabled = enabled;
    print('🔧 Auto drying: ${enabled ? "Enabled" : "Disabled"}');
  }

  Future<void> manualTrigger() async {
    print('🧪 Manual trigger activated');
    await _onJemuranClosed();
  }

  Map<String, dynamic> getStatus() {
    return {
      'autoStartEnabled': _autoStartEnabled,
      'isMonitoring': _isMonitoring,
      'dryerActive': dryerProvider.isActive,
      'currentWeight': weightProvider.currentWeight,
      'dryingProgress': weightProvider.dryingProgress,
      'isDryingComplete': weightProvider.isDryingComplete,
    };
  }

  void dispose() {
    _controlListener?.cancel();
    _weightListener?.cancel();
    _checkTimer?.cancel();
    print('🛑 Smart Drying Service disposed');
  }
}