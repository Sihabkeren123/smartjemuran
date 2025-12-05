import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';
import '../providers/control_provider.dart';
import '../providers/weight_provider.dart';
import '../providers/dryer_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/sensor_card.dart';
import '../widgets/bottom_navigation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await Future.wait([
          Provider.of<SensorProvider>(context, listen: false).initialize(),
          Provider.of<ControlProvider>(context, listen: false).initialize(),
          Provider.of<DryerProvider>(context, listen: false).initialize(),
          Provider.of<WeightProvider>(context, listen: false).initialize(),
        ]).timeout(const Duration(seconds: 10));

        if (!mounted) return;
        debugPrint('✅ All providers initialized');
      } catch (e) {
        if (!mounted) return;
        debugPrint('⚠️ Provider init error: $e');
      }
    });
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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildStatusCard(isDark),
                          const SizedBox(height: 20),
                          _buildSensorCards(isDark),
                          const SizedBox(height: 20),
                          _buildQuickActions(isDark),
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF374151) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.home_outlined, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Jemuran',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Color(0xFF1F2937),
                  ),
                ),
                Text(
                  'Sistem Otomatis Jemuran Pintar',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Consumer<SensorProvider>(
            builder: (context, sensorProvider, child) {
              return Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: sensorProvider.isConnected
                          ? const Color(0xFF10B981)
                          : const Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    sensorProvider.isConnected ? 'Terhubung' : 'Terputus',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white70 : Color(0xFF6B7280),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(bool isDark) {
    return Consumer<ControlProvider>(
      builder: (context, controlProvider, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF374151) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha:0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'Status Jemuran',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: controlProvider.isOpen
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: controlProvider.isOpen
                        ? const Color(0xFFBBF7D0)
                        : const Color(0xFFBFDBFE),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      controlProvider.isOpen
                          ? Icons.check_circle
                          : Icons.shield,
                      color: controlProvider.isOpen
                          ? const Color(0xFF166534)
                          : const Color(0xFF1E3A8A),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        controlProvider.isOpen
                            ? 'Terbuka - Aman untuk Menjemur'
                            : 'Tertutup - Terlindung dari Hujan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: controlProvider.isOpen
                              ? const Color(0xFF166534)
                              : const Color(0xFF1E3A8A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSensorCards(bool isDark) {
    return Consumer<SensorProvider>(
      builder: (context, sensorProvider, child) {
        return Column(
          children: [
            SensorCard(
              title: 'Sensor Hujan',
              value: '${sensorProvider.rainLevel.toStringAsFixed(0)}%',
              status: sensorProvider.rainLevel > 20
                  ? 'Hujan Terdeteksi'
                  : 'Tidak Ada Hujan',
              progress: sensorProvider.rainLevel / 100,
              gradient: const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              icon: Icons.water_drop,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            SensorCard(
              title: 'Kelembapan',
              value: '${sensorProvider.humidity.toStringAsFixed(0)}%',
              status: sensorProvider.humidity > 80
                  ? 'Tinggi'
                  : sensorProvider.humidity > 60 ? 'Normal' : 'Rendah',
              progress: sensorProvider.humidity / 100,
              gradient: const LinearGradient(
                colors: [Color(0xFF2DD4BF), Color(0xFF3B82F6)],
              ),
              icon: Icons.opacity,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            SensorCard(
              title: 'Sensor Cahaya',
              value: '${sensorProvider.lightLevel.toStringAsFixed(0)} lux',
              status: sensorProvider.lightLevel > 700
                  ? 'Cerah'
                  : sensorProvider.lightLevel > 300 ? 'Berawan' : 'Gelap',
              progress: sensorProvider.lightLevel / 1000,
              gradient: const LinearGradient(
                colors: [Color(0xFFFBBF24), Color(0xFFF97316)],
              ),
              icon: Icons.wb_sunny,
              isDark: isDark,
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickActions(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aksi Cepat',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  'Kontrol',
                  Icons.tune,
                  const Color(0xFF3B82F6),
                      () => Navigator.pushNamed(context, '/control'),
                  isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  'Statistik',
                  Icons.bar_chart,
                  const Color(0xFF10B981),
                      () => Navigator.pushNamed(context, '/statistics'),
                  isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  'Dryer',
                  Icons.local_fire_department,
                  const Color(0xFFEF4444),
                      () => Navigator.pushNamed(context, '/dryer'),
                  isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  'Berat',
                  Icons.monitor_weight,
                  const Color(0xFF8B5CF6),
                      () => Navigator.pushNamed(context, '/weight'),
                  isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(
      String title, IconData icon, Color color, VoidCallback onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? color.withValues(alpha:0.2) : color.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha:isDark ? 0.4 : 0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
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