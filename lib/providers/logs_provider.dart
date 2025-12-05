// providers/logs_provider.dart
import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/log_entry.dart';

class LogsProvider with ChangeNotifier {
  List<LogEntry> _logs = [];
  bool _isLoading = false;
  String? _error;

  List<LogEntry> get logs => _logs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  Future<void> fetchLogs() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // ✅ PERBAIKI PATH: dari '/logs' menjadi '/smartJemuran/logs'
      DatabaseReference logsRef = _database.child('smartJemuran/logs');
      DatabaseEvent event = await logsRef.once();

      DataSnapshot snapshot = event.snapshot;

      if (snapshot.value != null) {
        Map<dynamic, dynamic> logsData = snapshot.value as Map<dynamic, dynamic>;
        _logs = _convertRealtimeDBToLogEntries(logsData);
      } else {
        _logs = [];
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Gagal memuat logs: $e';
      notifyListeners();
      print('Error fetching logs: $e');
    }
  }

  List<LogEntry> _convertRealtimeDBToLogEntries(Map<dynamic, dynamic> logsData) {
    List<LogEntry> logs = [];

    logsData.forEach((key, value) {
      try {
        final data = Map<String, dynamic>.from(value as Map<dynamic, dynamic>);

        logs.add(LogEntry(
          id: key.toString(),
          title: data['title'] ?? _getTitleFromMessage(data['message'] ?? ''),
          message: data['message'] ?? '',
          level: _convertToLogLevel(data['level'] ?? 'info'),
          category: _convertToLogCategory(data['category'] ?? 'system'),
          timestamp: _parseTimestamp(data),
          details: data['details'],
          metadata: data['metadata'] != null
              ? Map<String, dynamic>.from(data['metadata'])
              : null,
        ));
      } catch (e) {
        print('Error parsing log $key: $e');
      }
    });

    // Urutkan berdasarkan timestamp terbaru
    logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return logs;
  }

  DateTime _parseTimestamp(Map<String, dynamic> data) {
    // Coba parse dari field timestamp
    if (data['timestamp'] != null) {
      try {
        return DateTime.parse(data['timestamp'].toString());
      } catch (e) {
        print('Error parsing timestamp: $e');
      }
    }

    // Fallback ke waktu sekarang
    return DateTime.now();
  }

  LogLevel _convertToLogLevel(String level) {
    switch (level.toLowerCase()) {
      case 'warning': return LogLevel.warning;
      case 'error': return LogLevel.error;
      case 'success': return LogLevel.success;
      default: return LogLevel.info;
    }
  }

  LogCategory _convertToLogCategory(String category) {
    switch (category.toLowerCase()) {
      case 'user': return LogCategory.user;
      case 'sensor': return LogCategory.sensor;
      case 'control': return LogCategory.control;
      default: return LogCategory.system;
    }
  }

  String _getTitleFromMessage(String message) {
    if (message.contains('Drying threshold')) return 'Threshold Updated';
    if (message.contains('ditutup') || message.contains('tertutup')) return 'Jemuran Tertutup';
    if (message.contains('dibuka') || message.contains('terbuka')) return 'Jemuran Terbuka';
    if (message.contains('sensor')) return 'Sensor Update';
    if (message.contains('Firebase')) return 'Firebase Sync';
    if (message.contains('System') || message.contains('system')) return 'System Event';

    // Ambil beberapa kata pertama sebagai title
    final words = message.split(' ');
    return words.length > 3 ? '${words.take(3).join(' ')}...' : message;
  }

  Future<void> addLog({
    required String title,
    required String message,
    required String level,
    required String category,
    String? details,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // ✅ PERBAIKI PATH: dari '/logs' menjadi '/smartJemuran/logs'
      DatabaseReference logsRef = _database.child('smartJemuran/logs');
      String newId = DateTime.now().millisecondsSinceEpoch.toString();

      await logsRef.child(newId).set({
        'id': newId,
        'title': title,
        'message': message,
        'level': level,
        'category': category,
        'timestamp': DateTime.now().toIso8601String(),
        'details': details,
        'metadata': metadata,
      });
    } catch (e) {
      print('Error adding log: $e');
    }
  }

  Future<void> clearAllLogs() async {
    try {
      // ✅ PERBAIKI PATH: dari '/logs' menjadi '/smartJemuran/logs'
      DatabaseReference logsRef = _database.child('smartJemuran/logs');
      await logsRef.remove();
      _logs = [];
      notifyListeners();
    } catch (e) {
      _error = 'Gagal menghapus logs: $e';
      notifyListeners();
    }
  }

  // Method untuk realtime updates (optional)
  void startRealtimeUpdates() {
    // ✅ PERBAIKI PATH: dari '/logs' menjadi '/smartJemuran/logs'
    DatabaseReference logsRef = _database.child('smartJemuran/logs');
    logsRef.onValue.listen((DatabaseEvent event) {
      if (event.snapshot.value != null) {
        Map<dynamic, dynamic> logsData = event.snapshot.value as Map<dynamic, dynamic>;
        _logs = _convertRealtimeDBToLogEntries(logsData);
        notifyListeners();
      }
    });
  }
}