import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/dryer_provider.dart';
import '../providers/settings_provider.dart';
import '../models/dryer_data.dart';
import '../widgets/bottom_navigation.dart';

class DryerControlScreen extends StatefulWidget {
  @override
  _DryerControlScreenState createState() => _DryerControlScreenState();
}

class _DryerControlScreenState extends State<DryerControlScreen> {
  int _currentIndex = 5;
  final TextEditingController _durationController = TextEditingController();

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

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
                    child: ListView(
                      padding: EdgeInsets.all(16),
                      children: [
                        _buildDryerStatus(isDark),
                        SizedBox(height: 20),
                        _buildQuickSettings(isDark),
                        SizedBox(height: 20),
                        _buildControlButtons(isDark),
                      ],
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
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back,
                color: isDark ? Colors.white : Color(0xFF1F2937)),
          ),
          Expanded(
            child: Text(
              'Dryer Control',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Consumer<DryerProvider>(
            builder: (context, dryerProvider, child) {
              return Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (dryerProvider.isActive
                      ? Color(0xFFEF4444)
                      : Color(0xFF6B7280))
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  dryerProvider.isActive
                      ? Icons.local_fire_department
                      : Icons.power_settings_new,
                  color: dryerProvider.isActive
                      ? Color(0xFFEF4444)
                      : Color(0xFF6B7280),
                  size: 20,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDryerStatus(bool isDark) {
    return Consumer<DryerProvider>(
      builder: (context, dryerProvider, child) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  if (dryerProvider.isActive) {
                    _showEmergencyStopDialog(isDark);
                  } else {
                    _showStartDryingDialog(isDark);
                  }
                },
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: dryerProvider.isActive
                          ? [Color(0xFFEF4444), Color(0xFFDC2626)]
                          : [Color(0xFF6B7280), Color(0xFF4B5563)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (dryerProvider.isActive
                            ? Color(0xFFEF4444)
                            : Color(0xFF6B7280))
                            .withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        dryerProvider.isActive
                            ? Icons.local_fire_department
                            : Icons.power_settings_new,
                        color: Colors.white,
                        size: 40,
                      ),
                      SizedBox(height: 8),
                      Text(
                        dryerProvider.statusText,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (dryerProvider.isActive) ...[
                        Text(
                          '${dryerProvider.temperature.toInt()}°C',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildStatusItem(
                      'Temperature',
                      '${dryerProvider.temperature.toInt()}°C',
                      Icons.thermostat,
                      Color(0xFFEF4444),
                      isDark,
                    ),
                  ),
                  Expanded(
                    child: _buildStatusItem(
                      'Fan Speed',
                      '${dryerProvider.fanSpeed}%',
                      Icons.air,
                      Color(0xFF3B82F6),
                      isDark,
                    ),
                  ),
                  Expanded(
                    child: _buildStatusItem(
                      'Time Left',
                      _formatDuration(dryerProvider.remainingTime),
                      Icons.schedule,
                      Color(0xFF10B981),
                      isDark,
                    ),
                  ),
                ],
              ),
              if (dryerProvider.isActive) ...[
                SizedBox(height: 20),
                LinearProgressIndicator(
                  value: dryerProvider.dryingDuration.inSeconds > 0
                      ? (dryerProvider.dryingDuration.inSeconds -
                      dryerProvider.remainingTime.inSeconds) /
                      dryerProvider.dryingDuration.inSeconds
                      : 0.0,
                  backgroundColor: isDark ? Color(0xFF4B5563) : Color(0xFFE5E7EB),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFEF4444)),
                  minHeight: 8,
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${dryerProvider.mode.displayName} Mode',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : Color(0xFF374151),
                      ),
                    ),
                    Text(
                      '${dryerProvider.powerConsumption.toStringAsFixed(1)} kW',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ],
              if (dryerProvider.lastError.isNotEmpty) ...[
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: Color(0xFFEF4444).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Color(0xFFEF4444), size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          dryerProvider.lastError,
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFFEF4444),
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

  Widget _buildQuickSettings(bool isDark) {
    return Consumer<DryerProvider>(
      builder: (context, dryerProvider, child) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Settings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Color(0xFF1F2937),
                ),
              ),
              SizedBox(height: 16),

              // Temperature Control
              Text(
                'Target Temperature: ${dryerProvider.targetTemperature}°C',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : Color(0xFF374151),
                ),
              ),
              SizedBox(height: 8),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: Color(0xFFEF4444),
                  thumbColor: Color(0xFFEF4444),
                  overlayColor: Color(0xFFEF4444).withValues(alpha: 0.2),
                ),
                child: Slider(
                  value: dryerProvider.targetTemperature.toDouble(),
                  min: 25,
                  max: 60,
                  divisions: 35,
                  onChanged: dryerProvider.isActive
                      ? null
                      : (value) =>
                      dryerProvider.setTargetTemperature(value.toInt()),
                ),
              ),

              SizedBox(height: 16),

              // Duration Display
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Duration:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Color(0xFF374151),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Color(0xFFEF4444).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _formatDuration(dryerProvider.dryingDuration),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12),

              // Duration Input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _durationController,
                      keyboardType: TextInputType.number,
                      enabled: !dryerProvider.isActive,
                      style: TextStyle(
                          color: isDark ? Colors.white : Color(0xFF1F2937)),
                      decoration: InputDecoration(
                        labelText: 'Enter minutes',
                        labelStyle: TextStyle(
                            color: isDark ? Colors.white70 : Color(0xFF6B7280)),
                        hintText: 'e.g., 30, 60, 120',
                        hintStyle: TextStyle(
                            color: isDark ? Colors.white38 : Color(0xFF9CA3AF)),
                        suffixText: 'min',
                        suffixStyle: TextStyle(
                            color: isDark ? Colors.white70 : Color(0xFF6B7280)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: isDark
                                  ? Color(0xFF4B5563)
                                  : Color(0xFFE5E7EB)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                          BorderSide(color: Color(0xFFEF4444), width: 2),
                        ),
                        filled: true,
                        fillColor: isDark ? Color(0xFF1F2937) : Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: dryerProvider.isActive
                        ? null
                        : () {
                      final minutes =
                      int.tryParse(_durationController.text);
                      if (minutes != null &&
                          minutes >= 1 &&
                          minutes <= 480) {
                        dryerProvider.setDryingDuration(
                            Duration(minutes: minutes));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                            Text('Duration set to $minutes minutes'),
                            backgroundColor: Color(0xFF10B981),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        _durationController.clear();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Enter minutes between 1-480 (8 hours)'),
                            backgroundColor: Color(0xFFEF4444),
                            duration: Duration(seconds: 3),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFEF4444),
                      padding:
                      EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('Set',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),

              SizedBox(height: 16),

              // Quick Presets
              Text(
                'Quick presets:',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : Color(0xFF6B7280),
                ),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [30, 60, 90, 120, 180, 240].map((minutes) {
                  final duration = Duration(minutes: minutes);
                  final isSelected = dryerProvider.dryingDuration == duration;
                  return GestureDetector(
                    onTap: dryerProvider.isActive
                        ? null
                        : () {
                      dryerProvider.setDryingDuration(duration);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content:
                          Text('Duration set to $minutes minutes'),
                          backgroundColor: Color(0xFF10B981),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    child: Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Color(0xFFEF4444)
                            : (isDark
                            ? Color(0xFF1F2937)
                            : Color(0xFFF3F4F6)),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? Color(0xFFEF4444)
                              : (isDark
                              ? Color(0xFF4B5563)
                              : Color(0xFFE5E7EB)),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        '${minutes}m',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : (isDark
                              ? Colors.white70
                              : Color(0xFF6B7280)),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildControlButtons(bool isDark) {
    return Consumer<DryerProvider>(
      builder: (context, dryerProvider, child) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dryer Controls',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Color(0xFF1F2937),
                ),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: dryerProvider.isLoading
                          ? null
                          : (dryerProvider.isActive
                          ? () => dryerProvider.stopDrying()
                          : () => _showStartDryingDialog(isDark)),
                      icon: dryerProvider.isLoading
                          ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                          : Icon(
                        dryerProvider.isActive
                            ? Icons.stop
                            : Icons.play_arrow,
                        color: Colors.white,
                      ),
                      label: Text(
                        dryerProvider.isLoading
                            ? 'Processing...'
                            : (dryerProvider.isActive
                            ? 'Stop Drying'
                            : 'Start Drying'),
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: dryerProvider.isActive
                            ? Color(0xFFEF4444)
                            : Color(0xFF10B981),
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: dryerProvider.isActive
                          ? () => _showEmergencyStopDialog(isDark)
                          : null,
                      icon: Icon(Icons.emergency, color: Color(0xFFDC2626)),
                      label: Text(
                        'Emergency Stop',
                        style: TextStyle(color: Color(0xFFDC2626)),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Color(0xFFDC2626)),
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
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

  // Helper methods
  Widget _buildStatusItem(
      String label, String value, IconData icon, Color color, bool isDark) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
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
      ],
    );
  }

  Widget _buildSettingRow(
      String label, String value, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Color(0xFFEF4444)),
        SizedBox(width: 8),
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white70 : Color(0xFF6B7280),
          ),
        ),
        Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      String twoDigits(int n) => n.toString().padLeft(2, '0');
      String hours = twoDigits(duration.inHours);
      String minutes = twoDigits(duration.inMinutes.remainder(60));
      return '$hours:$minutes';
    } else {
      return '${duration.inMinutes} min';
    }
  }

  void _showStartDryingDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => Consumer<DryerProvider>(
        builder: (context, provider, child) {
          return AlertDialog(
            backgroundColor: isDark ? Color(0xFF374151) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.local_fire_department, color: Color(0xFFEF4444)),
                SizedBox(width: 12),
                Text(
                  'Start Drying?',
                  style: TextStyle(
                      color: isDark ? Colors.white : Color(0xFF1F2937)),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Confirm drying with these settings:',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Color(0xFF6B7280),
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 16),
                _buildSettingRow(
                  'Mode',
                  provider.mode.displayName,
                  Icons.settings,
                  isDark,
                ),
                SizedBox(height: 8),
                _buildSettingRow(
                  'Temperature',
                  '${provider.targetTemperature}°C',
                  Icons.thermostat,
                  isDark,
                ),
                SizedBox(height: 8),
                _buildSettingRow(
                  'Duration',
                  _formatDuration(provider.dryingDuration),
                  Icons.schedule,
                  isDark,
                ),
                SizedBox(height: 8),
                _buildSettingRow(
                  'Power',
                  '~${(provider.targetTemperature * 0.05).toStringAsFixed(1)} kW',
                  Icons.bolt,
                  isDark,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton.icon(
                onPressed: provider.isLoading
                    ? null
                    : () {
                  Navigator.pop(context);
                  provider.startDrying();
                },
                icon: provider.isLoading
                    ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : Icon(Icons.play_arrow),
                label: Text(provider.isLoading ? 'Starting...' : 'Start'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEmergencyStopDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Color(0xFF374151) : Colors.white,
        title: Row(
          children: [
            Icon(Icons.emergency, color: Color(0xFFDC2626)),
            SizedBox(width: 8),
            Text('Emergency Stop',
                style: TextStyle(
                    color: isDark ? Colors.white : Color(0xFF1F2937))),
          ],
        ),
        content: Text(
          'Are you sure you want to perform an emergency stop?\n\n'
              'This will immediately stop all dryer operations.',
          style: TextStyle(color: isDark ? Colors.white70 : Color(0xFF6B7280)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<DryerProvider>(context, listen: false)
                  .emergencyStop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFDC2626),
            ),
            child: Text('Emergency Stop'),
          ),
        ],
      ),
    );
  }

  void _navigateToPage(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/control');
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