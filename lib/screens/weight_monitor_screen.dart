import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/weight_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/bottom_navigation.dart';
import '../models/weight_data.dart';

class WeightMonitorScreen extends StatefulWidget {
  @override
  _WeightMonitorScreenState createState() => _WeightMonitorScreenState();
}

class _WeightMonitorScreenState extends State<WeightMonitorScreen> {
  int _currentIndex = 6;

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
                          _buildCurrentWeightCard(isDark),
                          SizedBox(height: 16),
                          _buildWeightChartCard(isDark),
                          SizedBox(height: 16),
                          _buildSettingsCard(isDark),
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
              'Weight Monitor',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFF8B5CF6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.monitor_weight,
              color: Color(0xFF8B5CF6),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentWeightCard(bool isDark) {
    return Consumer<WeightProvider>(
      builder: (context, weightProvider, child) {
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
            children: [
              // Current Weight Display
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: _getWeightStatusColors(weightProvider.status),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _getWeightStatusColors(weightProvider.status)[0].withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${weightProvider.currentWeight.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'KG',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Text(
                _getStatusText(weightProvider.status),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Color(0xFF1F2937),
                ),
              ),
              SizedBox(height: 20),

              // Weight Info
              if (weightProvider.initialWeight > 0) ...[
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? Color(0xFF1F2937) : Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow('Initial Weight', '${weightProvider.initialWeight.toStringAsFixed(2)} kg', Icons.scale, isDark),
                      Divider(height: 20),
                      _buildInfoRow('Weight Lost', '${weightProvider.weightLoss.toStringAsFixed(2)} kg', Icons.trending_down, isDark),
                      Divider(height: 20),
                      _buildInfoRow('Drying Progress', '${weightProvider.dryingProgress.toStringAsFixed(1)}%', Icons.water_drop, isDark),
                      if (weightProvider.isDryingActive) ...[
                        Divider(height: 20),
                        _buildInfoRow('Status', weightProvider.isDryingComplete ? 'Dry ✓' : 'Drying...', Icons.info, isDark),
                      ],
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

  Widget _buildInfoRow(String label, String value, IconData icon, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: isDark ? Colors.white70 : Color(0xFF6B7280)),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : Color(0xFF6B7280),
              ),
            ),
          ],
        ),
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

  Widget _buildWeightChartCard(bool isDark) {
    return Consumer<WeightProvider>(
      builder: (context, weightProvider, child) {
        if (weightProvider.weightHistory.isEmpty) {
          return Container(
            padding: EdgeInsets.all(40),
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
              children: [
                Icon(Icons.show_chart, size: 48, color: isDark ? Colors.white38 : Color(0xFFD1D5DB)),
                SizedBox(height: 12),
                Text(
                  'No weight history yet',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          height: 280,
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
              Text(
                'Weight History',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Color(0xFF1F2937),
                ),
              ),
              SizedBox(height: 16),
              Expanded(
                child: LineChart(
                  _buildWeightChart(weightProvider.weightHistory, isDark),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingsCard(bool isDark) {
    return Consumer<WeightProvider>(
      builder: (context, weightProvider, child) {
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
                'Settings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Color(0xFF1F2937),
                ),
              ),
              SizedBox(height: 20),

              // Drying Threshold Slider
              Text(
                'Drying Threshold',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Color(0xFF374151),
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Auto-stop drying when weight reduced by ${(weightProvider.dryingThreshold * 100).toStringAsFixed(0)}% from initial weight',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white70 : Color(0xFF6B7280),
                ),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    '10%',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white60 : Color(0xFF9CA3AF),
                    ),
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Color(0xFF8B5CF6),
                        thumbColor: Color(0xFF8B5CF6),
                        inactiveTrackColor: isDark ? Color(0xFF4B5563) : Color(0xFFE5E7EB),
                      ),
                      child: Slider(
                        value: weightProvider.dryingThreshold,
                        min: 0.1,
                        max: 0.5,
                        divisions: 8,
                        onChanged: (value) => weightProvider.setDryingThreshold(value),
                      ),
                    ),
                  ),
                  Text(
                    '50%',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white60 : Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Center(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Color(0xFF8B5CF6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(weightProvider.dryingThreshold * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B5CF6),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24),

              // Smart Drying Toggle
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF1F2937) : Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      color: weightProvider.smartDryingEnabled ? Color(0xFF10B981) : (isDark ? Colors.white54 : Color(0xFF9CA3AF)),
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Smart Drying',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Color(0xFF374151),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Auto-start drying based on weight',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.white70 : Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: weightProvider.smartDryingEnabled,
                      onChanged: weightProvider.setSmartDryingEnabled,
                      activeColor: Color(0xFF10B981),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showCalibrateDialog(weightProvider, isDark),
                      icon: Icon(Icons.tune, size: 18),
                      label: Text('Calibrate'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Color(0xFF6366F1),
                        side: BorderSide(color: Color(0xFF6366F1)),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showResetDialog(weightProvider, isDark),
                      icon: Icon(Icons.refresh, size: 18),
                      label: Text('Reset'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Color(0xFFEF4444),
                        side: BorderSide(color: Color(0xFFEF4444)),
                        padding: EdgeInsets.symmetric(vertical: 12),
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

  List<Color> _getWeightStatusColors(WeightStatus status) {
    switch (status) {
      case WeightStatus.monitoring:
        return [Color(0xFF6B7280), Color(0xFF4B5563)];
      case WeightStatus.drying:
        return [Color(0xFF3B82F6), Color(0xFF1E40AF)];
      case WeightStatus.complete:
        return [Color(0xFF10B981), Color(0xFF059669)];
      case WeightStatus.error:
        return [Color(0xFFEF4444), Color(0xFFDC2626)];
      case WeightStatus.calibrating:
        return [Color(0xFFF59E0B), Color(0xFFD97706)];
    }
  }

  String _getStatusText(WeightStatus status) {
    switch (status) {
      case WeightStatus.monitoring:
        return 'Monitoring';
      case WeightStatus.drying:
        return 'Drying Active';
      case WeightStatus.complete:
        return 'Dry!';
      case WeightStatus.error:
        return 'Error';
      case WeightStatus.calibrating:
        return 'Calibrating...';
    }
  }

  LineChartData _buildWeightChart(List<WeightData> history, bool isDark) {
    final spots = <FlSpot>[];
    final recent = history.take(20).toList().reversed.toList();

    for (int i = 0; i < recent.length; i++) {
      spots.add(FlSpot(i.toDouble(), recent[i].currentWeight));
    }

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: isDark ? Color(0xFF4B5563) : Color(0xFFE5E7EB),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toStringAsFixed(1),
                style: TextStyle(
                  color: isDark ? Colors.white70 : Color(0xFF6B7280),
                  fontSize: 10,
                ),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: Color(0xFF8B5CF6),
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 4,
                color: Color(0xFF8B5CF6),
                strokeWidth: 2,
                strokeColor: Colors.white,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            color: Color(0xFF8B5CF6).withOpacity(0.2),
          ),
        ),
      ],
    );
  }

  void _showCalibrateDialog(WeightProvider provider, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Color(0xFF374151) : Colors.white,
        title: Row(
          children: [
            Icon(Icons.tune, color: Color(0xFF6366F1)),
            SizedBox(width: 8),
            Text('Calibrate Sensor', style: TextStyle(color: isDark ? Colors.white : Color(0xFF1F2937))),
          ],
        ),
        content: Text(
          'Ensure jemuran is empty before calibrating.',
          style: TextStyle(color: isDark ? Colors.white70 : Color(0xFF6B7280)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.calibrateScale();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Scale calibrated')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF6366F1)),
            child: Text('Calibrate'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(WeightProvider provider, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Color(0xFF374151) : Colors.white,
        title: Row(
          children: [
            Icon(Icons.warning, color: Color(0xFFEF4444)),
            SizedBox(width: 8),
            Text('Reset Weight Data', style: TextStyle(color: isDark ? Colors.white : Color(0xFF1F2937))),
          ],
        ),
        content: Text(
          'This will reset all weight tracking data.',
          style: TextStyle(color: isDark ? Colors.white70 : Color(0xFF6B7280)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.resetWeightTracking();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Weight data reset')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFEF4444)),
            child: Text('Reset'),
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