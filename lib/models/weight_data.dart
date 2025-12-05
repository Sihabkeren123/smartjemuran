// models/weight_data.dart
import 'package:flutter/foundation.dart';

enum WeightStatus {
  monitoring,
  drying,
  complete,
  error,
  calibrating
}

class WeightData {
  final double currentWeight;
  final double initialWeight;
  final double weightLoss;
  final double dryingProgress;
  final DateTime timestamp;
  final WeightStatus status;

  WeightData({
    required this.currentWeight,
    required this.initialWeight,
    required this.weightLoss,
    required this.dryingProgress,
    required this.timestamp,
    required this.status,
  });

  // Factory constructor untuk dari JSON
  factory WeightData.fromJson(Map<String, dynamic> json) {
    return WeightData(
      currentWeight: (json['currentWeight'] ?? 0.0).toDouble(),
      initialWeight: (json['initialWeight'] ?? 0.0).toDouble(),
      weightLoss: (json['weightLoss'] ?? 0.0).toDouble(),
      dryingProgress: (json['dryingProgress'] ?? 0.0).toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
      status: WeightStatus.values.firstWhere(
            (e) => e.toString().split('.').last == json['status'],
        orElse: () => WeightStatus.monitoring,
      ),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'currentWeight': currentWeight,
      'initialWeight': initialWeight,
      'weightLoss': weightLoss,
      'dryingProgress': dryingProgress,
      'timestamp': timestamp.toIso8601String(),
      'status': status.toString().split('.').last,
    };
  }

  // Helper method untuk mendapatkan display status
  String get statusDisplay {
    switch (status) {
      case WeightStatus.monitoring:
        return 'Monitoring';
      case WeightStatus.drying:
        return 'Drying';
      case WeightStatus.complete:
        return 'Complete';
      case WeightStatus.error:
        return 'Error';
      case WeightStatus.calibrating:
        return 'Calibrating';
    }
  }
}