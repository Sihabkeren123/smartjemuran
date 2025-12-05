class AppConstants {
  // App Info
  static const String appName = 'Smart Jemuran';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Sistem Otomatis Jemuran Pintar';

  // Firebase Collections
  static const String sensorDataPath = 'smartJemuran/sensorData';
  static const String controlPath = 'smartJemuran/control';
  static const String settingsPath = 'smartJemuran/settings';
  static const String logsPath = 'smartJemuran/logs';
  static const String statusPath = 'smartJemuran/status';

  // Default Values
  static const int defaultRainThreshold = 20;
  static const int defaultHumidityThreshold = 80;
  static const int defaultUpdateInterval = 3; // seconds

  // Sensor Limits
  static const double minRainLevel = 0.0;
  static const double maxRainLevel = 100.0;
  static const double minHumidity = 0.0;
  static const double maxHumidity = 100.0;
  static const double minLightLevel = 0.0;
  static const double maxLightLevel = 1000.0;
  static const double minTemperature = -10.0;
  static const double maxTemperature = 50.0;

  // Connection Timeout
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration dataUpdateTimeout = Duration(seconds: 10);

  // Chart Configuration
  static const int maxChartDataPoints = 50;
  static const int defaultChartDays = 7;

  // Notification Configuration
  static const Duration notificationThrottle = Duration(minutes: 5);

  // Colors (Hex values for consistency)
  static const int primaryBlue = 0xFF3B82F6;
  static const int successGreen = 0xFF10B981;
  static const int warningYellow = 0xFFF59E0B;
  static const int errorRed = 0xFFEF4444;
  static const int infoBlue = 0xFF6366F1;

  // Gradient Colors
  static const List<int> rainGradient = [0xFF667EEA, 0xFF764BA2];
  static const List<int> humidityGradient = [0xFF2DD4BF, 0xFF3B82F6];
  static const List<int> lightGradient = [0xFFFBBF24, 0xFFF97316];
  static const List<int> backgroundGradient = [0xFFEBF4FF, 0xFFC7D2FE];
}