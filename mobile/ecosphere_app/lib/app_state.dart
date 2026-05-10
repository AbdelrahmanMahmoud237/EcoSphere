import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ActivityRecord {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String impact;
  final String tag;

  ActivityRecord({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.impact,
    required this.tag,
  });
}

class AppState {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  final ValueNotifier<List<ActivityRecord>> activities = ValueNotifier([
    ActivityRecord(icon: Icons.directions_walk_rounded, color: const Color(0xFF10B981), title: 'Morning Walk', subtitle: '2.4 km · 35 min ago', impact: '+0.8 kg', tag: 'GPS'),
    ActivityRecord(icon: Icons.receipt_long_rounded, color: const Color(0xFF8B5CF6), title: 'Electric Bill', subtitle: 'March 2026 · AI verified', impact: '+12.5 kg', tag: 'AI'),
    ActivityRecord(icon: Icons.directions_bike_rounded, color: const Color(0xFF06B6D4), title: 'Cycling to School', subtitle: '5.1 km · Yesterday', impact: '+1.4 kg', tag: 'GPS'),
  ]);

  final ValueNotifier<double> totalCo2Offset = ValueNotifier(24.5);
  final ValueNotifier<double> totalKm = ValueNotifier(12.4);

  void addActivity(ActivityRecord record, double co2, [double km = 0]) {
    activities.value = [record, ...activities.value];
    totalCo2Offset.value += co2;
    totalKm.value += km;
  }
}
