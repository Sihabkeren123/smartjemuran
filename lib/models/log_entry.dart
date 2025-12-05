
enum LogLevel { info, warning, error, success }
enum LogCategory { system, user, sensor, control }

class LogEntry {
final String id;
final String title;
final String message;
final LogLevel level;
final LogCategory category;
final DateTime timestamp;
final String? details;
final Map<String, dynamic>? metadata;

LogEntry({
required this.id,
required this.title,
required this.message,
required this.level,
required this.category,
required this.timestamp,
this.details,
this.metadata,
});

factory LogEntry.fromJson(Map<String, dynamic> json) {
return LogEntry(
id: json['id'] ?? '',
title: json['title'] ?? '',
message: json['message'] ?? '',
level: _parseLogLevel(json['level']),
category: _parseLogCategory(json['category']),
timestamp: _parseTimestamp(json['timestamp']),
details: json['details'],
metadata: json['metadata'] != null
? Map<String, dynamic>.from(json['metadata'])
    : null,
);
}

Map<String, dynamic> toJson() {
return {
'id': id,
'title': title,
'message': message,
'level': level.toString().split('.').last,
'category': category.toString().split('.').last,
'timestamp': timestamp.toIso8601String(),
'details': details,
'metadata': metadata,
};
}

// Helper methods for parsing enums
static LogLevel _parseLogLevel(dynamic value) {
if (value == null) return LogLevel.info;

if (value is LogLevel) return value;

final levelStr = value.toString().toLowerCase();
switch (levelStr) {
case 'warning':
return LogLevel.warning;
case 'error':
return LogLevel.error;
case 'success':
return LogLevel.success;
case 'info':
default:
return LogLevel.info;
}
}

static LogCategory _parseLogCategory(dynamic value) {
if (value == null) return LogCategory.system;

if (value is LogCategory) return value;

final categoryStr = value.toString().toLowerCase();
switch (categoryStr) {
case 'user':
return LogCategory.user;
case 'sensor':
return LogCategory.sensor;
case 'control':
return LogCategory.control;
case 'system':
default:
return LogCategory.system;
}
}

static DateTime _parseTimestamp(dynamic value) {
if (value == null) return DateTime.now();

if (value is DateTime) return value;

try {
return DateTime.parse(value.toString());
} catch (e) {
return DateTime.now();
}
}

// Factory constructors for common log types
factory LogEntry.systemInfo({
required String title,
required String message,
String? details,
Map<String, dynamic>? metadata,
}) {
return LogEntry(
id: _generateId(),
title: title,
message: message,
level: LogLevel.info,
category: LogCategory.system,
timestamp: DateTime.now(),
details: details,
metadata: metadata,
);
}

factory LogEntry.systemError({
required String title,
required String message,
String? details,
Map<String, dynamic>? metadata,
}) {
return LogEntry(
id: _generateId(),
title: title,
message: message,
level: LogLevel.error,
category: LogCategory.system,
timestamp: DateTime.now(),
details: details,
metadata: metadata,
);
}

factory LogEntry.userAction({
required String title,
required String message,
String? details,
Map<String, dynamic>? metadata,
}) {
return LogEntry(
id: _generateId(),
title: title,
message: message,
level: LogLevel.success,
category: LogCategory.user,
timestamp: DateTime.now(),
details: details,
metadata: metadata,
);
}

factory LogEntry.sensorReading({
required String title,
required String message,
LogLevel level = LogLevel.info,
String? details,
Map<String, dynamic>? metadata,
}) {
return LogEntry(
id: _generateId(),
title: title,
message: message,
level: level,
category: LogCategory.sensor,
timestamp: DateTime.now(),
details: details,
metadata: metadata,
);
}

factory LogEntry.controlAction({
required String title,
required String message,
LogLevel level = LogLevel.info,
String? details,
Map<String, dynamic>? metadata,
}) {
return LogEntry(
id: _generateId(),
title: title,
message: message,
level: level,
category: LogCategory.control,
timestamp: DateTime.now(),
details: details,
metadata: metadata,
);
}

// Generate unique ID
static String _generateId() {
return DateTime.now().millisecondsSinceEpoch.toString();
}

// Utility methods
String get levelText {
switch (level) {
case LogLevel.info:
return 'INFO';
case LogLevel.warning:
return 'WARNING';
case LogLevel.error:
return 'ERROR';
case LogLevel.success:
return 'SUCCESS';
}
}

String get categoryText {
switch (category) {
case LogCategory.system:
return 'SYSTEM';
case LogCategory.user:
return 'USER';
case LogCategory.sensor:
return 'SENSOR';
case LogCategory.control:
return 'CONTROL';
}
}

bool get isError => level == LogLevel.error;
bool get isWarning => level == LogLevel.warning;
bool get isSuccess => level == LogLevel.success;
bool get isInfo => level == LogLevel.info;

bool get isSystemLog => category == LogCategory.system;
bool get isUserLog => category == LogCategory.user;
bool get isSensorLog => category == LogCategory.sensor;
bool get isControlLog => category == LogCategory.control;

// Copy with method
LogEntry copyWith({
String? id,
String? title,
String? message,
LogLevel? level,
LogCategory? category,
DateTime? timestamp,
String? details,
Map<String, dynamic>? metadata,
}) {
return LogEntry(
id: id ?? this.id,
title: title ?? this.title,
message: message ?? this.message,
level: level ?? this.level,
category: category ?? this.category,
timestamp: timestamp ?? this.timestamp,
details: details ?? this.details,
metadata: metadata ?? this.metadata,
);
}

@override
String toString() {
return 'LogEntry(id: $id, title: $title, level: $level, category: $category, timestamp: $timestamp)';
}

@override
bool operator ==(Object other) {
if (identical(this, other)) return true;

return other is LogEntry &&
other.id == id &&
other.title == title &&
other.message == message &&
other.level == level &&
other.category == category &&
other.timestamp == timestamp;
}

@override
int get hashCode {
return id.hashCode ^
title.hashCode ^
message.hashCode ^
level.hashCode ^
category.hashCode ^
timestamp.hashCode;
}
}

// Extension untuk filtering logs
extension LogEntryFiltering on List<LogEntry> {
List<LogEntry> filterByLevel(LogLevel level) {
return where((log) => log.level == level).toList();
}

List<LogEntry> filterByCategory(LogCategory category) {
return where((log) => log.category == category).toList();
}

List<LogEntry> filterByDateRange(DateTime start, DateTime end) {
return where((log) =>
log.timestamp.isAfter(start) && log.timestamp.isBefore(end)
).toList();
}

List<LogEntry> filterByToday() {
final now = DateTime.now();
final startOfDay = DateTime(now.year, now.month, now.day);
final endOfDay = startOfDay.add(Duration(days: 1));
return filterByDateRange(startOfDay, endOfDay);
}

List<LogEntry> filterErrors() {
return where((log) => log.isError).toList();
}

List<LogEntry> filterWarnings() {
return where((log) => log.isWarning).toList();
}

List<LogEntry> sortByTimestamp({bool ascending = false}) {
final sorted = List<LogEntry>.from(this);
sorted.sort((a, b) {
return ascending
? a.timestamp.compareTo(b.timestamp)
    : b.timestamp.compareTo(a.timestamp);
});
return sorted;
}
}

// Utility class untuk membuat log entries yang umum digunakan
class LogFactory {
static LogEntry connectionEstablished() {
return LogEntry.systemInfo(
title: 'Connection Established',
message: 'Successfully connected to Firebase database',
metadata: {'timestamp': DateTime.now().toIso8601String()},
);
}

static LogEntry connectionLost() {
return LogEntry.systemError(
title: 'Connection Lost',
message: 'Lost connection to Firebase database',
details: 'Attempting to reconnect automatically...',
);
}

static LogEntry jemuranOpened({required String source}) {
return LogEntry.controlAction(
title: 'Jemuran Opened',
message: 'Jemuran has been opened',
level: LogLevel.success,
metadata: {
'action': 'open',
'source': source,
'timestamp': DateTime.now().toIso8601String(),
},
);
}

static LogEntry jemuranClosed({required String source, String? reason}) {
return LogEntry.controlAction(
title: 'Jemuran Closed',
message: reason != null
? 'Jemuran closed due to $reason'
    : 'Jemuran has been closed',
level: LogLevel.info,
metadata: {
'action': 'close',
'source': source,
'reason': reason,
'timestamp': DateTime.now().toIso8601String(),
},
);
}

static LogEntry autoClosedRain({required double rainLevel, required int threshold}) {
return LogEntry.controlAction(
title: 'Auto Close - Rain Detected',
message: 'Jemuran automatically closed due to rain detection ($rainLevel% > $threshold%)',
level: LogLevel.warning,
details: 'Rain sensor detected $rainLevel% moisture level, exceeding threshold of $threshold%',
metadata: {
'action': 'auto_close',
'trigger': 'rain',
'rainLevel': rainLevel,
'threshold': threshold,
},
);
}

static LogEntry autoClosedHumidity({required double humidity, required int threshold}) {
return LogEntry.controlAction(
title: 'Auto Close - High Humidity',
message: 'Jemuran automatically closed due to high humidity ($humidity% > $threshold%)',
level: LogLevel.warning,
details: 'Humidity sensor detected $humidity%, exceeding threshold of $threshold%',
metadata: {
'action': 'auto_close',
'trigger': 'humidity',
'humidity': humidity,
'threshold': threshold,
},
);
}

static LogEntry sensorError({required String sensorType, required String error}) {
return LogEntry.sensorReading(
title: 'Sensor Error',
message: '$sensorType sensor error: $error',
level: LogLevel.error,
details: 'Please check sensor connections and calibration',
metadata: {
'sensorType': sensorType,
'error': error,
'needsAttention': true,
},
);
}

static LogEntry settingsChanged({required String setting, required dynamic oldValue, required dynamic newValue}) {
return LogEntry.userAction(
title: 'Settings Changed',
message: '$setting changed from $oldValue to $newValue',
metadata: {
'setting': setting,
'oldValue': oldValue,
'newValue': newValue,
},
);
}

static LogEntry emergencyClose() {
return LogEntry.controlAction(
title: 'Emergency Close Activated',
message: 'Emergency close protocol activated by user',
level: LogLevel.error,
details: 'Auto mode disabled. Manual intervention required.',
metadata: {
'action': 'emergency_close',
'autoModeDisabled': true,
'priority': 'high',
},
);
}

static LogEntry systemStartup() {
return LogEntry.systemInfo(
title: 'System Startup',
message: 'Smart Jemuran system initialized successfully',
metadata: {
'version': '1.0.0',
'platform': 'flutter',
},
);
}
}