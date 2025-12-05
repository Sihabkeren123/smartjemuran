// screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/bottom_navigation.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _currentIndex = 3;
  bool _isTestingConnection = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SettingsProvider>(context, listen: false).checkConnection();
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
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildUserProfile(isDark),
                          SizedBox(height: 20),
                          _buildNotificationSettings(isDark, settingsProvider),
                          SizedBox(height: 20),
                          _buildSystemSettings(isDark, settingsProvider),
                          SizedBox(height: 20),
                          _buildDeviceSettings(isDark, settingsProvider),
                          SizedBox(height: 20),
                          _buildAboutSection(isDark),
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
              'Pengaturan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildUserProfile(bool isDark) {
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
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Color(0xFF3B82F6),
            child: Icon(Icons.person, color: Colors.white, size: 30),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profil Pengguna',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'user@smartjemuran.com',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Color(0xFF6B7280),
                  ),
                ),
                SizedBox(height: 4),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Premium',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.edit, color: isDark ? Colors.white70 : Color(0xFF6B7280)),
        ],
      ),
    );
  }

  Widget _buildNotificationSettings(bool isDark, SettingsProvider settingsProvider) {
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
            'Notifikasi',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: 16),
          _buildSettingItem(
            'Notifikasi Push',
            'Terima notifikasi push dari sistem',
            Icons.notifications,
            settingsProvider.pushNotifications,
            settingsProvider.setPushNotifications,
            isDark,
          ),
          _buildSettingItem(
            'Notifikasi Hujan',
            'Peringatan saat hujan terdeteksi',
            Icons.water_drop,
            settingsProvider.rainNotifications,
            settingsProvider.setRainNotifications,
            isDark,
          ),
          _buildSettingItem(
            'Notifikasi Sistem',
            'Update status sistem dan pemeliharaan',
            Icons.system_update,
            settingsProvider.systemNotifications,
            settingsProvider.setSystemNotifications,
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildSystemSettings(bool isDark, SettingsProvider settingsProvider) {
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
            'Sistem',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: 16),
          _buildSettingItem(
            'Mode Gelap',
            'Aktifkan tampilan mode gelap',
            Icons.dark_mode,
            settingsProvider.darkMode,
            settingsProvider.setDarkMode,
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceSettings(bool isDark, SettingsProvider settingsProvider) {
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
            'Pengaturan Perangkat',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: 16),
          _buildClickableSettingItem(
            'Test Koneksi',
            'Periksa koneksi ke perangkat ESP32',
            Icons.wifi_find,
                () => _testConnection(context),
            isDark,
          ),
          _buildClickableSettingItem(
            'Reset Sistem',
            'Kembalikan semua pengaturan ke default',
            Icons.restore,
                () => _showResetDialog(context),
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection(bool isDark) {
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
            'Tentang',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: 16),
          _buildInfoItem('Versi Aplikasi', '1.0.0', isDark),
          _buildInfoItem('Build Number', '100', isDark),
          _buildInfoItem('Tanggal Update Terakhir', '15 Januari 2024', isDark),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showPrivacyPolicy(),
                  icon: Icon(Icons.privacy_tip, color: Color(0xFF3B82F6)),
                  label: Text(
                    'Kebijakan Privasi',
                    style: TextStyle(color: Color(0xFF3B82F6)),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Color(0xFF1F2937) : Colors.white,
                    elevation: 0,
                    side: BorderSide(color: Color(0xFF3B82F6)),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showTermsOfService(),
                  icon: Icon(Icons.description, color: Color(0xFF3B82F6)),
                  label: Text(
                    'Syarat Layanan',
                    style: TextStyle(color: Color(0xFF3B82F6)),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Color(0xFF1F2937) : Colors.white,
                    elevation: 0,
                    side: BorderSide(color: Color(0xFF3B82F6)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget helper methods
  Widget _buildSettingItem(
      String title,
      String subtitle,
      IconData icon,
      bool value,
      ValueChanged<bool> onChanged,
      bool isDark,
      ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Color(0xFF3B82F6), size: 20),
          ),
          SizedBox(width: 12),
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
                  subtitle,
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

  Widget _buildClickableSettingItem(
      String title,
      String subtitle,
      IconData icon,
      VoidCallback onTap,
      bool isDark,
      ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(4),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Color(0xFF3B82F6), size: 20),
              ),
              SizedBox(width: 12),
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
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios,
                  color: isDark ? Colors.white70 : Color(0xFF6B7280),
                  size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, bool isDark) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.white : Color(0xFF1F2937),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3B82F6),
            ),
          ),
        ],
      ),
    );
  }

  void _testConnection(BuildContext context) async {
    setState(() {
      _isTestingConnection = true;
    });

    await Provider.of<SettingsProvider>(context, listen: false).testConnection();

    await Future.delayed(Duration(seconds: 1));

    setState(() {
      _isTestingConnection = false;
    });
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Sistem'),
        content: Text('Apakah Anda yakin ingin mereset semua pengaturan ke default? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<SettingsProvider>(context, listen: false).resetToDefaults();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFDC2626)),
            child: Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Kebijakan Privasi'),
        content: SingleChildScrollView(
          child: Text(
            'Smart Jemuran menghormati privasi Anda. Data yang dikumpulkan hanya digunakan untuk keperluan sistem jemuran otomatis dan tidak dibagikan ke pihak ketiga.',
            style: TextStyle(fontSize: 16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Syarat Layanan'),
        content: SingleChildScrollView(
          child: Text(
            'Dengan menggunakan aplikasi Smart Jemuran, Anda menyetujui syarat dan ketentuan penggunaan sistem jemuran otomatis ini.',
            style: TextStyle(fontSize: 16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Tutup'),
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