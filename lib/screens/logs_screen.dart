import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/logs_provider.dart';
import '../widgets/bottom_navigation.dart';
import '../models/log_entry.dart';

class LogsScreen extends StatefulWidget {
  @override
  _LogsScreenState createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 4;
  late TabController _tabController;
  String selectedFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final logsProvider = Provider.of<LogsProvider>(context, listen: false);
      logsProvider.fetchLogs();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
                  _buildFilterSection(isDark),
                  _buildTabBar(isDark),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildAllLogsTab(isDark),
                        _buildSystemLogsTab(isDark),
                        _buildUserActionsTab(isDark),
                        _buildErrorLogsTab(isDark),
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
              'Activity Logs',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            onPressed: () => _showLogOptions(isDark),
            icon: Icon(Icons.more_vert, color: isDark ? Colors.white : Color(0xFF1F2937)),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(bool isDark) {
    return Container(
      padding: EdgeInsets.all(16),
      color: isDark ? Color(0xFF374151) : Colors.white,
      child: Row(
        children: [
          Icon(Icons.filter_list, color: isDark ? Colors.white70 : Color(0xFF6B7280)),
          SizedBox(width: 8),
          Text(
            'Filter: ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Color(0xFF1F2937),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Semua', 'Hari Ini', 'Error', 'Warning', 'Info']
                    .map((filter) => _buildFilterChip(filter, isDark))
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filter, bool isDark) {
    bool isSelected = selectedFilter == filter;
    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = filter;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? Color(0xFF3B82F6)
                : (isDark ? Color(0xFF1F2937) : Color(0xFFF3F4F6)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? Color(0xFF3B82F6)
                  : (isDark ? Color(0xFF4B5563) : Color(0xFFE5E7EB)),
            ),
          ),
          child: Text(
            filter,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? Colors.white
                  : (isDark ? Colors.white70 : Color(0xFF6B7280)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar(bool isDark) {
    return Container(
      color: isDark ? Color(0xFF374151) : Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: Color(0xFF3B82F6),
        unselectedLabelColor: isDark ? Colors.white70 : Color(0xFF6B7280),
        indicatorColor: Color(0xFF3B82F6),
        isScrollable: true,
        tabs: [
          Tab(text: 'Semua'),
          Tab(text: 'Sistem'),
          Tab(text: 'User'),
          Tab(text: 'Error'),
        ],
      ),
    );
  }

  List<LogEntry> _filterLogs(List<LogEntry> logs) {
    switch (selectedFilter) {
      case 'Hari Ini':
        final today = DateTime.now();
        return logs.where((log) {
          return log.timestamp.year == today.year &&
              log.timestamp.month == today.month &&
              log.timestamp.day == today.day;
        }).toList();

      case 'Error':
        return logs.where((log) => log.level == LogLevel.error).toList();

      case 'Warning':
        return logs.where((log) => log.level == LogLevel.warning).toList();

      case 'Info':
        return logs.where((log) => log.level == LogLevel.info).toList();

      case 'Semua':
      default:
        return logs;
    }
  }

  Widget _buildAllLogsTab(bool isDark) {
    List<LogEntry> logs = _generateSampleLogs();
    List<LogEntry> filteredLogs = _filterLogs(logs);

    if (filteredLogs.isEmpty) {
      return _buildEmptyState(isDark);
    }

    return RefreshIndicator(
      onRefresh: () async {
        await Provider.of<LogsProvider>(context, listen: false).fetchLogs();
      },
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: filteredLogs.length,
        itemBuilder: (context, index) {
          return _buildLogItem(filteredLogs[index], isDark);
        },
      ),
    );
  }

  Widget _buildSystemLogsTab(bool isDark) {
    List<LogEntry> systemLogs = _generateSampleLogs()
        .where((log) => log.category == LogCategory.system)
        .toList();

    List<LogEntry> filteredLogs = _filterLogs(systemLogs);

    if (filteredLogs.isEmpty) {
      return _buildEmptyState(isDark);
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: filteredLogs.length,
      itemBuilder: (context, index) {
        return _buildLogItem(filteredLogs[index], isDark);
      },
    );
  }

  Widget _buildUserActionsTab(bool isDark) {
    List<LogEntry> userLogs = _generateSampleLogs()
        .where((log) => log.category == LogCategory.user)
        .toList();

    List<LogEntry> filteredLogs = _filterLogs(userLogs);

    if (filteredLogs.isEmpty) {
      return _buildEmptyState(isDark);
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: filteredLogs.length,
      itemBuilder: (context, index) {
        return _buildLogItem(filteredLogs[index], isDark);
      },
    );
  }

  Widget _buildErrorLogsTab(bool isDark) {
    List<LogEntry> errorLogs = _generateSampleLogs()
        .where((log) => log.level == LogLevel.error || log.level == LogLevel.warning)
        .toList();

    List<LogEntry> filteredLogs = _filterLogs(errorLogs);

    if (filteredLogs.isEmpty) {
      return _buildEmptyState(isDark);
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: filteredLogs.length,
      itemBuilder: (context, index) {
        return _buildLogItem(filteredLogs[index], isDark);
      },
    );
  }

  Widget _buildEmptyState(bool isDark) {
    final logsProvider = Provider.of<LogsProvider>(context, listen: true);

    if (logsProvider.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: isDark ? Colors.white : Color(0xFF3B82F6),
            ),
            SizedBox(height: 16),
            Text(
              'Memuat logs...',
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.white70 : Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: isDark ? Color(0xFF6B7280) : Color(0xFF9CA3AF)),
          SizedBox(height: 16),
          Text(
            'Tidak ada log',
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.white70 : Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogItem(LogEntry log, bool isDark) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF374151) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: _getLogLevelColor(log.level).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _getLogLevelColor(log.level).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  _getLogLevelIcon(log.level),
                  color: _getLogLevelColor(log.level),
                  size: 16,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  log.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Color(0xFF1F2937),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getCategoryColor(log.category).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getCategoryText(log.category),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _getCategoryColor(log.category),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            log.message,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white70 : Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time, color: isDark ? Color(0xFF6B7280) : Color(0xFF9CA3AF), size: 14),
              SizedBox(width: 4),
              Text(
                _formatTimestamp(log.timestamp),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Color(0xFF6B7280) : Color(0xFF9CA3AF),
                ),
              ),
              if (log.details != null) ...[
                Spacer(),
                GestureDetector(
                  onTap: () => _showLogDetails(log, isDark),
                  child: Text(
                    'Details',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF3B82F6),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Color _getLogLevelColor(LogLevel level) {
    switch (level) {
      case LogLevel.info:
        return Color(0xFF3B82F6);
      case LogLevel.warning:
        return Color(0xFFF59E0B);
      case LogLevel.error:
        return Color(0xFFEF4444);
      case LogLevel.success:
        return Color(0xFF10B981);
      default:
        return Color(0xFF6B7280);
    }
  }

  IconData _getLogLevelIcon(LogLevel level) {
    switch (level) {
      case LogLevel.info:
        return Icons.info;
      case LogLevel.warning:
        return Icons.warning;
      case LogLevel.error:
        return Icons.error;
      case LogLevel.success:
        return Icons.check_circle;
      default:
        return Icons.circle;
    }
  }

  Color _getCategoryColor(LogCategory category) {
    switch (category) {
      case LogCategory.system:
        return Color(0xFF6366F1);
      case LogCategory.user:
        return Color(0xFF10B981);
      case LogCategory.sensor:
        return Color(0xFF3B82F6);
      case LogCategory.control:
        return Color(0xFFF59E0B);
      default:
        return Color(0xFF6B7280);
    }
  }

  String _getCategoryText(LogCategory category) {
    switch (category) {
      case LogCategory.system:
        return 'SYSTEM';
      case LogCategory.user:
        return 'USER';
      case LogCategory.sensor:
        return 'SENSOR';
      case LogCategory.control:
        return 'CONTROL';
      default:
        return 'UNKNOWN';
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    Duration diff = DateTime.now().difference(timestamp);

    if (diff.inMinutes < 1) {
      return 'Baru saja';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m yang lalu';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h yang lalu';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  void _showLogDetails(LogEntry log, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: isDark ? Color(0xFF374151) : Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: isDark ? Color(0xFF4B5563) : Color(0xFFE5E7EB)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Log Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: isDark ? Colors.white : Color(0xFF1F2937)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailItem('Title', log.title, isDark),
                    _buildDetailItem('Message', log.message, isDark),
                    _buildDetailItem('Level', log.level.toString().split('.').last, isDark),
                    _buildDetailItem('Category', _getCategoryText(log.category), isDark),
                    _buildDetailItem('Timestamp', log.timestamp.toString(), isDark),
                    if (log.details != null)
                      _buildDetailItem('Details', log.details!, isDark),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, bool isDark) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Color(0xFF9CA3AF) : Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Color(0xFF1F2937) : Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isDark ? Color(0xFF4B5563) : Color(0xFFE5E7EB)),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white : Color(0xFF1F2937),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogOptions(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Color(0xFF374151) : Colors.white,
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.refresh, color: isDark ? Colors.white : Color(0xFF1F2937)),
              title: Text('Refresh Logs', style: TextStyle(color: isDark ? Colors.white : Color(0xFF1F2937))),
              onTap: () {
                Navigator.pop(context);
                Provider.of<LogsProvider>(context, listen: false).fetchLogs();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Logs refreshed')),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.clear_all, color: isDark ? Colors.white : Color(0xFF1F2937)),
              title: Text('Clear All Logs', style: TextStyle(color: isDark ? Colors.white : Color(0xFF1F2937))),
              onTap: () {
                Navigator.pop(context);
                _showClearLogsDialog(isDark);
              },
            ),
            ListTile(
              leading: Icon(Icons.file_download, color: isDark ? Colors.white : Color(0xFF1F2937)),
              title: Text('Export Logs', style: TextStyle(color: isDark ? Colors.white : Color(0xFF1F2937))),
              onTap: () {
                Navigator.pop(context);
                _exportLogs();
              },
            ),
            ListTile(
              leading: Icon(Icons.settings, color: isDark ? Colors.white : Color(0xFF1F2937)),
              title: Text('Log Settings', style: TextStyle(color: isDark ? Colors.white : Color(0xFF1F2937))),
              onTap: () {
                Navigator.pop(context);
                _showLogSettings();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showClearLogsDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Color(0xFF374151) : Colors.white,
        title: Text('Clear All Logs', style: TextStyle(color: isDark ? Colors.white : Color(0xFF1F2937))),
        content: Text(
          'Apakah Anda yakin ingin menghapus semua log? Tindakan ini tidak dapat dibatalkan.',
          style: TextStyle(color: isDark ? Colors.white70 : Color(0xFF6B7280)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await Provider.of<LogsProvider>(context, listen: false).clearAllLogs();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('All logs cleared'),
                  backgroundColor: Color(0xFF10B981),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFEF4444)),
            child: Text('Clear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _exportLogs() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Exporting logs...')),
    );
  }

  void _showLogSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening log settings...')),
    );
  }

  List<LogEntry> _generateSampleLogs() {
    final logsProvider = Provider.of<LogsProvider>(context, listen: true);

    if (logsProvider.isLoading) {
      return [];
    }

    if (logsProvider.error != null) {
      print('Error loading logs: ${logsProvider.error}');
      return [];
    }

    return logsProvider.logs;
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