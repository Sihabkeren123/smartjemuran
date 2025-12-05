
class ChartData {
  final String label;
  final double value;
  final DateTime timestamp;
  final String? category;
  final Map<String, dynamic>? metadata;

  ChartData({
    required this.label,
    required this.value,
    required this.timestamp,
    this.category,
    this.metadata,
  });

  factory ChartData.fromJson(Map<String, dynamic> json) {
    return ChartData(
      label: json['label'] ?? '',
      value: (json['value'] ?? 0.0).toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
      category: json['category'],
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'value': value,
      'timestamp': timestamp.toIso8601String(),
      'category': category,
      'metadata': metadata,
    };
  }

  ChartData copyWith({
    String? label,
    double? value,
    DateTime? timestamp,
    String? category,
    Map<String, dynamic>? metadata,
  }) {
    return ChartData(
      label: label ?? this.label,
      value: value ?? this.value,
      timestamp: timestamp ?? this.timestamp,
      category: category ?? this.category,
      metadata: metadata ?? this.metadata,
    );
  }
}

// Specialized chart data classes
class SensorChartData extends ChartData {
  final String sensorType;
  final String unit;
  final double? minValue;
  final double? maxValue;

  SensorChartData({
    required String label,
    required double value,
    required DateTime timestamp,
    required this.sensorType,
    required this.unit,
    this.minValue,
    this.maxValue,
    String? category,
    Map<String, dynamic>? metadata,
  }) : super(
    label: label,
    value: value,
    timestamp: timestamp,
    category: category ?? sensorType,
    metadata: metadata,
  );

  factory SensorChartData.rain({
    required double value,
    required DateTime timestamp,
    String? label,
  }) {
    return SensorChartData(
      label: label ?? 'Rain',
      value: value,
      timestamp: timestamp,
      sensorType: 'rain',
      unit: '%',
      minValue: 0.0,
      maxValue: 100.0,
    );
  }

  factory SensorChartData.humidity({
    required double value,
    required DateTime timestamp,
    String? label,
  }) {
    return SensorChartData(
      label: label ?? 'Humidity',
      value: value,
      timestamp: timestamp,
      sensorType: 'humidity',
      unit: '%',
      minValue: 0.0,
      maxValue: 100.0,
    );
  }

  factory SensorChartData.light({
    required double value,
    required DateTime timestamp,
    String? label,
  }) {
    return SensorChartData(
      label: label ?? 'Light',
      value: value,
      timestamp: timestamp,
      sensorType: 'light',
      unit: 'lux',
      minValue: 0.0,
      maxValue: 1000.0,
    );
  }

  factory SensorChartData.temperature({
    required double value,
    required DateTime timestamp,
    String? label,
  }) {
    return SensorChartData(
      label: label ?? 'Temperature',
      value: value,
      timestamp: timestamp,
      sensorType: 'temperature',
      unit: '°C',
      minValue: -10.0,
      maxValue: 50.0,
    );
  }

  String get displayValue => '${value.toStringAsFixed(1)}$unit';

  bool get isWithinRange {
    if (minValue != null && value < minValue!) return false;
    if (maxValue != null && value > maxValue!) return false;
    return true;
  }
}

class ActivityChartData extends ChartData {
  final String activityType;
  final int count;

  ActivityChartData({
    required String label,
    required this.count,
    required DateTime timestamp,
    required this.activityType,
    String? category,
    Map<String, dynamic>? metadata,
  }) : super(
    label: label,
    value: count.toDouble(),
    timestamp: timestamp,
    category: category ?? 'activity',
    metadata: metadata,
  );

  factory ActivityChartData.autoOpen({
    required int count,
    required DateTime timestamp,
  }) {
    return ActivityChartData(
      label: 'Auto Open',
      count: count,
      timestamp: timestamp,
      activityType: 'auto_open',
    );
  }

  factory ActivityChartData.autoClose({
    required int count,
    required DateTime timestamp,
  }) {
    return ActivityChartData(
      label: 'Auto Close',
      count: count,
      timestamp: timestamp,
      activityType: 'auto_close',
    );
  }

  factory ActivityChartData.manualControl({
    required int count,
    required DateTime timestamp,
  }) {
    return ActivityChartData(
      label: 'Manual Control',
      count: count,
      timestamp: timestamp,
      activityType: 'manual',
    );
  }

  String get displayCount => count.toString();
}

// Chart data aggregation and utility functions
class ChartDataProcessor {
  static List<ChartData> aggregateByHour(List<ChartData> data) {
    final Map<String, List<ChartData>> grouped = {};

    for (final item in data) {
      final hour = DateTime(
        item.timestamp.year,
        item.timestamp.month,
        item.timestamp.day,
        item.timestamp.hour,
      );
      final key = hour.toIso8601String();

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(item);
    }

    return grouped.entries.map((entry) {
      final hourData = entry.value;
      final avgValue = hourData.map((d) => d.value).reduce((a, b) => a + b) / hourData.length;

      return ChartData(
        label: '${DateTime.parse(entry.key).hour}:00',
        value: avgValue,
        timestamp: DateTime.parse(entry.key),
      );
    }).toList();
  }

  static List<ChartData> aggregateByDay(List<ChartData> data) {
    final Map<String, List<ChartData>> grouped = {};

    for (final item in data) {
      final day = DateTime(
        item.timestamp.year,
        item.timestamp.month,
        item.timestamp.day,
      );
      final key = day.toIso8601String();

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(item);
    }

    return grouped.entries.map((entry) {
      final dayData = entry.value;
      final avgValue = dayData.map((d) => d.value).reduce((a, b) => a + b) / dayData.length;
      final date = DateTime.parse(entry.key);

      return ChartData(
        label: '${date.day}/${date.month}',
        value: avgValue,
        timestamp: date,
      );
    }).toList();
  }

  static List<ChartData> filterByDateRange(
      List<ChartData> data,
      DateTime start,
      DateTime end,
      ) {
    return data.where((item) =>
    item.timestamp.isAfter(start) && item.timestamp.isBefore(end)
    ).toList();
  }

  static List<ChartData> getLastNDays(List<ChartData> data, int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return data.where((item) => item.timestamp.isAfter(cutoff)).toList();
  }

  static double getAverage(List<ChartData> data) {
    if (data.isEmpty) return 0.0;
    final sum = data.map((d) => d.value).reduce((a, b) => a + b);
    return sum / data.length;
  }

  static double getMax(List<ChartData> data) {
    if (data.isEmpty) return 0.0;
    return data.map((d) => d.value).reduce((a, b) => a > b ? a : b);
  }

  static double getMin(List<ChartData> data) {
    if (data.isEmpty) return 0.0;
    return data.map((d) => d.value).reduce((a, b) => a < b ? a : b);
  }

  static Map<String, double> getStatistics(List<ChartData> data) {
    if (data.isEmpty) {
      return {
        'average': 0.0,
        'max': 0.0,
        'min': 0.0,
        'count': 0.0,
      };
    }

    return {
      'average': getAverage(data),
      'max': getMax(data),
      'min': getMin(data),
      'count': data.length.toDouble(),
    };
  }
}

// Sample data generators for testing
class ChartDataGenerator {
  static List<SensorChartData> generateRainData(int days) {
    final data = <SensorChartData>[];
    final now = DateTime.now();

    for (int i = days; i >= 0; i--) {
      final timestamp = now.subtract(Duration(days: i));
      final value = (20 + (i % 3) * 15 + (i % 5) * 5).toDouble();

      data.add(SensorChartData.rain(
        value: value.clamp(0, 100),
        timestamp: timestamp,
      ));
    }

    return data;
  }

  static List<SensorChartData> generateHumidityData(int days) {
    final data = <SensorChartData>[];
    final now = DateTime.now();

    for (int i = days; i >= 0; i--) {
      final timestamp = now.subtract(Duration(days: i));
      final value = (55 + (i % 4) * 8 + (i % 6) * 3).toDouble();

      data.add(SensorChartData.humidity(
        value: value.clamp(30, 100),
        timestamp: timestamp,
      ));
    }

    return data;
  }

  static List<SensorChartData> generateLightData(int days) {
    final data = <SensorChartData>[];
    final now = DateTime.now();

    for (int i = days; i >= 0; i--) {
      final timestamp = now.subtract(Duration(days: i));
      final value = (600 + (i % 7) * 50 + (i % 3) * 100).toDouble();

      data.add(SensorChartData.light(
        value: value.clamp(0, 1000),
        timestamp: timestamp,
      ));
    }

    return data;
  }

  static List<ActivityChartData> generateActivityData(int days) {
    final data = <ActivityChartData>[];
    final now = DateTime.now();

    for (int i = days; i >= 0; i--) {
      final timestamp = now.subtract(Duration(days: i));

      data.addAll([
        ActivityChartData.autoOpen(
          count: (2 + i % 3),
          timestamp: timestamp,
        ),
        ActivityChartData.autoClose(
          count: (1 + i % 2),
          timestamp: timestamp,
        ),
        ActivityChartData.manualControl(
          count: (i % 4),
          timestamp: timestamp,
        ),
      ]);
    }

    return data;
  }
}