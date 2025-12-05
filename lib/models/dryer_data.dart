class DryerData {
  final bool isActive;
  final double temperature;
  final int fanSpeed;
  final Duration remainingTime;
  final DryerMode mode;
  final double powerConsumption;
  final DateTime startTime;
  final DateTime? endTime;
  final bool isHeaterOn;
  final bool isFanOn;
  final int targetTemperature;

  DryerData({
    required this.isActive,
    required this.temperature,
    required this.fanSpeed,
    required this.remainingTime,
    required this.mode,
    required this.powerConsumption,
    required this.startTime,
    this.endTime,
    required this.isHeaterOn,
    required this.isFanOn,
    required this.targetTemperature,
  });

  factory DryerData.fromJson(Map<String, dynamic> json) {
    return DryerData(
      isActive: json['isActive'] ?? false,
      temperature: (json['temperature'] ?? 0.0).toDouble(),
      fanSpeed: json['fanSpeed'] ?? 0,
      remainingTime: Duration(seconds: json['remainingTime'] ?? 0),
      mode: DryerMode.values.firstWhere(
            (e) => e.toString().split('.').last == json['mode'],
        orElse: () => DryerMode.auto,
      ),
      powerConsumption: (json['powerConsumption'] ?? 0.0).toDouble(),
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      isHeaterOn: json['isHeaterOn'] ?? false,
      isFanOn: json['isFanOn'] ?? false,
      targetTemperature: json['targetTemperature'] ?? 40,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isActive': isActive,
      'temperature': temperature,
      'fanSpeed': fanSpeed,
      'remainingTime': remainingTime.inSeconds,
      'mode': mode.toString().split('.').last,
      'powerConsumption': powerConsumption,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'isHeaterOn': isHeaterOn,
      'isFanOn': isFanOn,
      'targetTemperature': targetTemperature,
    };
  }

  // Calculate efficiency based on power consumption and performance
  double get efficiency {
    if (powerConsumption <= 0) return 100.0;
    final optimalPower = targetTemperature * 0.02; // Mock calculation
    return (optimalPower / powerConsumption * 100).clamp(0.0, 100.0);
  }

  // Get total runtime
  Duration get totalRuntime {
    if (endTime != null) {
      return endTime!.difference(startTime);
    }
    return DateTime.now().difference(startTime);
  }

  // Check if drying is in progress
  bool get isDrying => isActive && remainingTime.inSeconds > 0;

  // Get status text
  String get statusText {
    if (!isActive) return 'Off';
    if (remainingTime.inSeconds <= 0) return 'Complete';
    return 'Drying';
  }

  // Copy with method
  DryerData copyWith({
    bool? isActive,
    double? temperature,
    int? fanSpeed,
    Duration? remainingTime,
    DryerMode? mode,
    double? powerConsumption,
    DateTime? startTime,
    DateTime? endTime,
    bool? isHeaterOn,
    bool? isFanOn,
    int? targetTemperature,
  }) {
    return DryerData(
      isActive: isActive ?? this.isActive,
      temperature: temperature ?? this.temperature,
      fanSpeed: fanSpeed ?? this.fanSpeed,
      remainingTime: remainingTime ?? this.remainingTime,
      mode: mode ?? this.mode,
      powerConsumption: powerConsumption ?? this.powerConsumption,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isHeaterOn: isHeaterOn ?? this.isHeaterOn,
      isFanOn: isFanOn ?? this.isFanOn,
      targetTemperature: targetTemperature ?? this.targetTemperature,
    );
  }
}

enum DryerMode { auto, gentle, normal, intensive, custom, eco }

extension DryerModeExtension on DryerMode {
  String get displayName {
    switch (this) {
      case DryerMode.auto:
        return 'Auto';
      case DryerMode.gentle:
        return 'Gentle';
      case DryerMode.normal:
        return 'Normal';
      case DryerMode.intensive:
        return 'Intensive';
      case DryerMode.custom:
        return 'Custom';
      case DryerMode.eco:
        return 'Eco';
    }
  }

  String get description {
    switch (this) {
      case DryerMode.auto:
        return 'Smart automatic drying';
      case DryerMode.gentle:
        return 'Low heat, delicate fabrics';
      case DryerMode.normal:
        return 'Standard drying cycle';
      case DryerMode.intensive:
        return 'High heat, fast drying';
      case DryerMode.custom:
        return 'User-defined settings';
      case DryerMode.eco:
        return 'Energy saving mode';
    }
  }

  int get defaultTemperature {
    switch (this) {
      case DryerMode.auto:
        return 45;
      case DryerMode.gentle:
        return 35;
      case DryerMode.normal:
        return 40;
      case DryerMode.intensive:
        return 55;
      case DryerMode.custom:
        return 40;
      case DryerMode.eco:
        return 30;
    }
  }

  int get defaultFanSpeed {
    switch (this) {
      case DryerMode.auto:
        return 60;
      case DryerMode.gentle:
        return 40;
      case DryerMode.normal:
        return 70;
      case DryerMode.intensive:
        return 100;
      case DryerMode.custom:
        return 60;
      case DryerMode.eco:
        return 30;
    }
  }

  Duration get defaultDuration {
    switch (this) {
      case DryerMode.auto:
        return Duration(hours: 2);
      case DryerMode.gentle:
        return Duration(hours: 3);
      case DryerMode.normal:
        return Duration(hours: 2);
      case DryerMode.intensive:
        return Duration(hours: 1, minutes: 30);
      case DryerMode.custom:
        return Duration(hours: 2);
      case DryerMode.eco:
        return Duration(hours: 4);
    }
  }
}