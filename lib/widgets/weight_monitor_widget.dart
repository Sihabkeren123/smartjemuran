import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/weight_provider.dart';
import '../models/weight_data.dart';

class WeightMonitorWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<WeightProvider>(
      builder: (context, weightProvider, child) {
        return Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _getStatusGradient(weightProvider.status),
            ),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Weight Monitor',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Icon(
                    _getStatusIcon(weightProvider.status),
                    color: Colors.white,
                    size: 32,
                  ),
                ],
              ),
              SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${weightProvider.currentWeight.toStringAsFixed(2)} kg',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Current Weight',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (weightProvider.isDryingActive) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${(100 - weightProvider.dryingProgress).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Remaining',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),

              if (weightProvider.isDryingActive) ...[
                SizedBox(height: 12),
                LinearProgressIndicator(
                  value: weightProvider.dryingProgress / 100,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Drying: ${weightProvider.dryingProgress.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    Text(
                      'Target: ${(weightProvider.dryingThreshold * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ] else if (weightProvider.status == WeightStatus.complete) ...[
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Drying Complete! (${weightProvider.dryingProgress.toStringAsFixed(0)}%)',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ] else if (weightProvider.currentWeight > 0.5 && weightProvider.initialWeight > 0) ...[
                SizedBox(height: 8),
                Text(
                  'Monitoring: ${weightProvider.weightLoss.toStringAsFixed(2)} kg lost',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  List<Color> _getStatusGradient(WeightStatus status) {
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
      default:
        return [Color(0xFF6B7280), Color(0xFF4B5563)];
    }
  }

  IconData _getStatusIcon(WeightStatus status) {
    switch (status) {
      case WeightStatus.monitoring:
        return Icons.monitor_weight;
      case WeightStatus.drying:
        return Icons.air;
      case WeightStatus.complete:
        return Icons.check_circle;
      case WeightStatus.error:
        return Icons.error;
      case WeightStatus.calibrating:
        return Icons.tune;
      default:
        return Icons.monitor_weight;
    }
  }
}