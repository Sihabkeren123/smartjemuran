import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:async';

class SensorProvider with ChangeNotifier {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref('smartJemuran');
  StreamSubscription? _sensorSubscription;

  // Sensor data
  double _rainLevel = 0.0;
  double _humidity = 65.0;
  double _lightLevel = 850.0;
  double _temperature = 28.0;
  bool _isConnected = false;
  DateTime? _lastUpdate;

  // Getters
  double get rainLevel => _rainLevel;
  double get humidity => _humidity;
  double get lightLevel => _lightLevel;
  double get temperature => _temperature;
  bool get isConnected => _isConnected;
  DateTime? get lastUpdate => _lastUpdate;

  Future<void> initialize() async {
    try {
      _startListening();
      _startConnectionCheck();
    } catch (e) {
      print('Error initializing sensor provider: $e');
    }
  }

  void _startListening() {
    _sensorSubscription?.cancel();
    _sensorSubscription = _databaseRef.child('sensorData').onValue.listen(
          (event) {
        if (event.snapshot.exists) {
          final data = event.snapshot.value as Map<dynamic, dynamic>;
          _updateSensorData(data);
          _isConnected = true;
          _lastUpdate = DateTime.now();
          notifyListeners();
        }
      },
      onError: (error) {
        print('Sensor data listener error: $error');
        _isConnected = false;
        notifyListeners();
      },
    );
  }

  void _updateSensorData(Map<dynamic, dynamic> data) {
    _rainLevel = (data['rain'] ?? 0.0).toDouble();
    _humidity = (data['humidity'] ?? 65.0).toDouble();
    _lightLevel = (data['light'] ?? 850.0).toDouble();
    _temperature = (data['temperature'] ?? 28.0).toDouble();
  }

  void _startConnectionCheck() {
    Timer.periodic(Duration(seconds: 30), (timer) {
      if (_lastUpdate != null) {
        final timeDiff = DateTime.now().difference(_lastUpdate!);
        if (timeDiff.inSeconds > 30) {
          _isConnected = false;
          notifyListeners();
        }
      }
    });
  }

  @override
  void dispose() {
    _sensorSubscription?.cancel();
    super.dispose();
  }
}
