import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/control_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/sensor_provider.dart';
import '../widgets/bottom_navigation.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  int _currentIndex = 1;
  bool _showDebugInfo = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        final isDark = settingsProvider.darkMode;
        final bgColor1 = isDark ? Color(0xFF1F2937) : Color(0xFFEBF4FF);
        final bgColor2 = isDark ? Color(0xFF374151) : Color(0xFFC7D2FE);

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [bgColor1, bgColor2],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(isDark),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildManualControl(isDark),
                          SizedBox(height: 20),
                          _buildAutoModeCard(isDark),
                          SizedBox(height: 20),
                          _buildScheduleCard(isDark),
                          SizedBox(height: 20),
                          _buildEmergencyControls(isDark),
                          if (_showDebugInfo) ...[
                            SizedBox(height: 20),
                            _buildDebugInfo(isDark),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: CustomBottomNavigation(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
              _navigateToPage(index);
            },
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF374151) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Color(0xFF1F2937)),
          ),
          Expanded(
            child: Text(
              'Kontrol Jemuran',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            icon: Icon(Icons.bug_report, color: isDark ? Colors.white70 : Color(0xFF6B7280)),
            onPressed: () {
              setState(() {
                _showDebugInfo = !_showDebugInfo;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentSensorStatus(bool isDark) {
    return Consumer2<SensorProvider, SettingsProvider>(
      builder: (context, sensorProvider, settingsProvider, child) {
        final rain = sensorProvider.rainLevel;
        final humidity = sensorProvider.humidity;
        final rainThreshold = settingsProvider.rainThreshold;
        final humidityThreshold = settingsProvider.humidityThreshold;

        final rainExceed = rain >= rainThreshold;
        final humidityExceed = humidity >= humidityThreshold;
        final shouldAutoClose = settingsProvider.autoMode && (rainExceed || humidityExceed);

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Status Sensor',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Color(0xFF1F2937),
                    ),
                  ),
                  if (shouldAutoClose)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Color(0xFFEF4444).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.warning, size: 14, color: Color(0xFFEF4444)),
                          SizedBox(width: 4),
                          Text(
                            'Auto Close Ready',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFEF4444),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildSensorItem(
                      'Hujan',
                      '${rain.toStringAsFixed(1)}%',
                      Icons.water_drop,
                      rainExceed ? Color(0xFFEF4444) : Color(0xFF3B82F6),
                      'Batas: $rainThreshold%',
                      isDark,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildSensorItem(
                      'Kelembapan',
                      '${humidity.toStringAsFixed(1)}%',
                      Icons.opacity,
                      humidityExceed ? Color(0xFFEF4444) : Color(0xFF6366F1),
                      'Batas: $humidityThreshold%',
                      isDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSensorItem(String label, String value, IconData icon, Color color, String threshold, bool isDark) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Color(0xFF1F2937),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white70 : Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: 4),
          Text(
            threshold,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualControl(bool isDark) {
    return Consumer<ControlProvider>(
      builder: (context, controlProvider, child) {
        final canOpen = !controlProvider.isOpen && !controlProvider.isLoading;
        final canClose = controlProvider.isOpen && !controlProvider.isLoading;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Kontrol Manual',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Color(0xFF1F2937),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: (controlProvider.isOpen ? Color(0xFF10B981) : Color(0xFFEF4444)).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: controlProvider.isOpen ? Color(0xFF10B981) : Color(0xFFEF4444),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          controlProvider.isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                          size: 20,
                          color: controlProvider.isOpen ? Color(0xFF10B981) : Color(0xFFEF4444),
                        ),
                        SizedBox(width: 6),
                        Text(
                          controlProvider.isOpen ? 'TERBUKA' : 'TERTUTUP',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: controlProvider.isOpen ? Color(0xFF10B981) : Color(0xFFEF4444),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: canOpen ? () => controlProvider.openJemuran() : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canOpen ? Color(0xFF10B981) : (isDark ? Color(0xFF374151) : Colors.grey.shade300),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: canOpen ? 4 : 0,
                      ),
                      icon: controlProvider.isLoading && !controlProvider.isOpen
                          ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : Icon(Icons.keyboard_arrow_up, size: 28),
                      label: Text(
                        controlProvider.isLoading && !controlProvider.isOpen ? 'Membuka...' : 'BUKA',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: canOpen ? Colors.white : (isDark ? Colors.white38 : Colors.grey.shade600),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: canClose ? () => controlProvider.closeJemuran() : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canClose ? Color(0xFFEF4444) : (isDark ? Color(0xFF374151) : Colors.grey.shade300),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: canClose ? 4 : 0,
                      ),
                      icon: controlProvider.isLoading && controlProvider.isOpen
                          ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : Icon(Icons.keyboard_arrow_down, size: 28),
                      label: Text(
                        controlProvider.isLoading && controlProvider.isOpen ? 'Menutup...' : 'TUTUP',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: canClose ? Colors.white : (isDark ? Colors.white38 : Colors.grey.shade600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF1F2937) : Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isDark ? Color(0xFF4B5563) : Color(0xFFE5E7EB)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: isDark ? Colors.white70 : Color(0xFF6B7280), size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Status: ${controlProvider.getStatusText()}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white70 : Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (controlProvider.lastCommandTime != null) ...[
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.access_time, color: isDark ? Colors.white70 : Color(0xFF6B7280), size: 16),
                          SizedBox(width: 8),
                          Text(
                            'Terakhir: ${_formatTime(controlProvider.lastCommandTime!)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white60 : Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (controlProvider.lastSource == 'esp32' || controlProvider.lastSource == 'auto') ...[
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Color(0xFF3B82F6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Color(0xFF3B82F6).withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Color(0xFF3B82F6), size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Dikendalikan oleh mode otomatis',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF3B82F6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Baru saja';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit yang lalu';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} jam yang lalu';
    } else {
      return '${difference.inDays} hari yang lalu';
    }
  }

  Widget _buildAutoModeCard(bool isDark) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Mode Otomatis',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Color(0xFF1F2937),
                        ),
                      ),
                      SizedBox(width: 8),
                      if (settingsProvider.autoMode)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Color(0xFF10B981).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'AKTIF',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Switch(
                    value: settingsProvider.autoMode,
                    onChanged: (value) {
                      settingsProvider.setAutoMode(value);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Mode otomatis ${value ? "diaktifkan" : "dinonaktifkan"}'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    activeColor: Color(0xFF10B981),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                'Jemuran akan otomatis menutup saat sensor mendeteksi hujan atau kelembapan tinggi',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : Color(0xFF6B7280),
                ),
              ),
              SizedBox(height: 24),
              _buildThresholdSlider(
                'Batas Hujan',
                settingsProvider.rainThreshold.toDouble(),
                0,
                100,
                    (value) => settingsProvider.setRainThreshold(value.toInt()),
                '${settingsProvider.rainThreshold}%',
                Color(0xFF3B82F6),
                isDark,
              ),
              SizedBox(height: 20),
              _buildThresholdSlider(
                'Batas Kelembapan',
                settingsProvider.humidityThreshold.toDouble(),
                0,
                100,
                    (value) => settingsProvider.setHumidityThreshold(value.toInt()),
                '${settingsProvider.humidityThreshold}%',
                Color(0xFF6366F1),
                isDark,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThresholdSlider(
      String title,
      double value,
      double min,
      double max,
      ValueChanged<double> onChanged,
      String displayValue,
      Color color,
      bool isDark,
      ) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF1F2937) : Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? Color(0xFF4B5563) : Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Color(0xFF1F2937),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  displayValue,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color,
              thumbColor: color,
              overlayColor: color.withOpacity(0.2),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: (max - min).toInt(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(bool isDark) {
    return Consumer<ControlProvider>(
      builder: (context, controlProvider, _) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jadwal Otomatis',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 16),
              _buildScheduleItem(
                title: 'Buka Otomatis',
                time: '06:00 AM',
                icon: Icons.wb_sunny,
                color: const Color(0xFFFBBF24),
                value: controlProvider.autoOpenSchedule,
                onChanged: (value) => controlProvider.setAutoOpenSchedule(value),
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _buildScheduleItem(
                title: 'Tutup Otomatis',
                time: '06:00 PM',
                icon: Icons.nightlight_round,
                color: const Color(0xFF6366F1),
                value: controlProvider.autoCloseSchedule,
                onChanged: (value) => controlProvider.setAutoCloseSchedule(value),
                isDark: isDark,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScheduleItem({
    required String title,
    required String time,
    required IconData icon,
    required Color color,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF1F2937) : Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? Color(0xFF4B5563) : Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Color(0xFF1F2937),
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Color(0xFF3B82F6),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyControls(bool isDark) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kontrol Darurat',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showEmergencyDialog(),
            icon: Icon(Icons.emergency, color: Colors.white),
            label: Text(
              'Tutup Darurat',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFDC2626),
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: Size(double.infinity, 50),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Gunakan hanya dalam situasi darurat. Akan menonaktifkan mode otomatis.',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white60 : Color(0xFF6B7280),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebugInfo(bool isDark) {
    return Consumer2<ControlProvider, SensorProvider>(
      builder: (context, controlProvider, sensorProvider, child) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF1F2937) : Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Color(0xFF4B5563) : Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bug_report, color: Color(0xFFF59E0B), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Debug Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              _buildDebugRow('Jemuran Status', controlProvider.isOpen ? 'OPEN' : 'CLOSED', isDark),
              _buildDebugRow('Last Command', controlProvider.lastCommand, isDark),
              _buildDebugRow('Source', controlProvider.lastSource, isDark),
              _buildDebugRow('Is Loading', controlProvider.isLoading ? 'Yes' : 'No', isDark),
              Divider(height: 20),
              _buildDebugRow('Rain Level', '${sensorProvider.rainLevel.toStringAsFixed(1)}%', isDark),
              _buildDebugRow('Humidity', '${sensorProvider.humidity.toStringAsFixed(1)}%', isDark),
              SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  controlProvider.forceSyncState();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('State synced from Firebase')),
                  );
                },
                icon: Icon(Icons.sync, size: 16),
                label: Text('Force Sync State'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF3B82F6),
                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDebugRow(String label, String value, bool isDark) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : Color(0xFF6B7280),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  void _showEmergencyDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Color(0xFFDC2626)),
              SizedBox(width: 8),
              Text('Konfirmasi Darurat'),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin melakukan penutupan darurat? '
                'Tindakan ini akan menonaktifkan mode otomatis.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Provider.of<ControlProvider>(context, listen: false).emergencyClose();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Penutupan darurat berhasil dilakukan'),
                    backgroundColor: Color(0xFFDC2626),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFDC2626)),
              child: Text('Ya, Tutup Darurat', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _navigateToPage(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/');
        break;
      case 1:
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/statistics');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/settings');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/logs');
        break;
      case 5:
        Navigator.pushReplacementNamed(context, '/dryer');
        break;
      case 6:
        Navigator.pushReplacementNamed(context, '/weight');
        break;
    }
  }
}