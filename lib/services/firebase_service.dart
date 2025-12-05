import 'package:firebase_database/firebase_database.dart';
import '../models/log_entry.dart';

class FirebaseService {
  static final FirebaseDatabase _database = FirebaseDatabase.instance;
  static final DatabaseReference _ref = _database.ref('smartJemuran');

  // Sensor Data Methods
  static Stream<Map<String, dynamic>> getSensorDataStream() {
    return _ref.child('sensorData').onValue.map((event) {
      if (event.snapshot.exists) {
        return Map<String, dynamic>.from(event.snapshot.value as Map);
      }
      return <String, dynamic>{};
    });
  }

  static Future<void> updateSensorData(Map<String, dynamic> data) async {
    try {
      await _ref.child('sensorData').update(data);
    } catch (e) {
      print('Error updating sensor data: $e');
      rethrow;
    }
  }

  // Control Methods
  static Stream<Map<String, dynamic>> getControlStream() {
    return _ref.child('control').onValue.map((event) {
      if (event.snapshot.exists) {
        return Map<String, dynamic>.from(event.snapshot.value as Map);
      }
      return <String, dynamic>{};
    });
  }

  static Future<void> sendCommand(String command, String source) async {
    try {
      final commandData = {
        'command': command,
        'timestamp': DateTime.now().toIso8601String(),
        'source': source,
      };
      await _ref.child('control').update(commandData);
    } catch (e) {
      print('Error sending command: $e');
      rethrow;
    }
  }

  // Settings Methods
  static Stream<Map<String, dynamic>> getSettingsStream() {
    return _ref.child('settings').onValue.map((event) {
      if (event.snapshot.exists) {
        return Map<String, dynamic>.from(event.snapshot.value as Map);
      }
      return <String, dynamic>{};
    });
  }

  static Future<void> updateSettings(Map<String, dynamic> settings) async {
    try {
      await _ref.child('settings').update(settings);
    } catch (e) {
      print('Error updating settings: $e');
      rethrow;
    }
  }

  // Logs Methods
  static Future<void> addLog(LogEntry log) async {
    try {
      await _ref.child('logs').push().set(log.toJson());
    } catch (e) {
      print('Error adding log: $e');
      rethrow;
    }
  }

  static Stream<List<LogEntry>> getLogsStream() {
    return _ref.child('logs').orderByChild('timestamp').onValue.map((event) {
      final logs = <LogEntry>[];
      if (event.snapshot.exists) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        data.forEach((key, value) {
          try {
            final logData = Map<String, dynamic>.from(value);
            logData['id'] = key;
            logs.add(LogEntry.fromJson(logData));
          } catch (e) {
            print('Error parsing log entry: $e');
          }
        });
      }
      // Sort by timestamp descending (newest first)
      logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return logs;
    });
  }

  // Statistics Methods
  static Future<Map<String, dynamic>> getStatistics(String period) async {
    try {
      // Calculate date range based on period
      final now = DateTime.now();
      DateTime startDate;

      switch (period.toLowerCase()) {
        case 'hari ini':
          startDate = DateTime(now.year, now.month, now.day);
          break;
        case 'minggu ini':
          startDate = now.subtract(Duration(days: 7));
          break;
        case 'bulan ini':
          startDate = DateTime(now.year, now.month, 1);
          break;
        case 'tahun ini':
          startDate = DateTime(now.year, 1, 1);
          break;
        default:
          startDate = DateTime(now.year, now.month, now.day);
      }

      // Get logs for the period
      final snapshot = await _ref
          .child('logs')
          .orderByChild('timestamp')
          .startAt(startDate.toIso8601String())
          .get();

      if (!snapshot.exists) {
        return _getDefaultStatistics();
      }

      final logs = <LogEntry>[];
      final data = Map<String, dynamic>.from(snapshot.value as Map);

      data.forEach((key, value) {
        try {
          final logData = Map<String, dynamic>.from(value);
          logData['id'] = key;
          logs.add(LogEntry.fromJson(logData));
        } catch (e) {
          print('Error parsing log for statistics: $e');
        }
      });

      return _calculateStatistics(logs);
    } catch (e) {
      print('Error getting statistics: $e');
      return _getDefaultStatistics();
    }
  }

  static Map<String, dynamic> _calculateStatistics(List<LogEntry> logs) {
    int totalActivations = 0;
    int autoCloseCount = 0;
    int manualControlCount = 0;
    int errorCount = 0;

    for (final log in logs) {
      if (log.category == LogCategory.control) {
        totalActivations++;
        if (log.message.contains('otomatis')) {
          autoCloseCount++;
        } else if (log.message.contains('manual')) {
          manualControlCount++;
        }
      }
      if (log.level == LogLevel.error) {
        errorCount++;
      }
    }

    return {
      'totalActivations': totalActivations,
      'autoCloseCount': autoCloseCount,
      'manualControlCount': manualControlCount,
      'errorCount': errorCount,
      'uptime': 98.5, // Mock data
      'averageHumidity': 65.2, // Mock data
    };
  }

  static Map<String, dynamic> _getDefaultStatistics() {
    return {
      'totalActivations': 0,
      'autoCloseCount': 0,
      'manualControlCount': 0,
      'errorCount': 0,
      'uptime': 0.0,
      'averageHumidity': 0.0,
    };
  }

  // Connection Check
  static Stream<bool> getConnectionStream() {
    return _database.ref('.info/connected').onValue.map((event) {
      return event.snapshot.value as bool? ?? false;
    });
  }
}