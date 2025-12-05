class Validators {
  static bool isValidThreshold(int value) {
    return value >= 0 && value <= 100;
  }

  static bool isValidUpdateInterval(int seconds) {
    return seconds >= 1 && seconds <= 60;
  }

  static bool isValidSensorValue(double value, String sensorType) {
    switch (sensorType.toLowerCase()) {
      case 'rain':
      case 'humidity':
        return value >= 0.0 && value <= 100.0;
      case 'light':
        return value >= 0.0 && value <= 1000.0;
      case 'temperature':
        return value >= -10.0 && value <= 50.0;
      default:
        return true;
    }
  }

  static bool isRecentTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    return difference.inMinutes < 10; // Consider data stale after 10 minutes
  }

  static String? validateEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$'); // Tambah $ dan tutup dengan benar
    if (!emailRegex.hasMatch(email)) {
      return 'Email tidak valid';
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName harus diisi';
    }
    return null;
  }
}