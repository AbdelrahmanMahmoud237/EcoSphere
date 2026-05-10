import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'carbon_engine.dart';

// ─── Verification Session ─────────────────────────────────────────
class VerificationSession {
  final String id;
  final DateTime timestamp;
  final String mode;
  final double distanceKm;
  final int durationSeconds;
  final double avgSpeedKmh;
  final double maxSpeedKmh;
  final double cadenceStepsMin;
  final double jerkMagnitude;
  final double accelVariance;
  final int stepCount;
  final double altitudeDeltaM;
  final CarbonResult carbon;
  final double aiConfidence;
  final String spoofRisk;
  final String verificationTag;
  final String aiExplanation;

  const VerificationSession({
    required this.id,
    required this.timestamp,
    required this.mode,
    required this.distanceKm,
    required this.durationSeconds,
    required this.avgSpeedKmh,
    required this.maxSpeedKmh,
    required this.cadenceStepsMin,
    required this.jerkMagnitude,
    required this.accelVariance,
    required this.stepCount,
    required this.altitudeDeltaM,
    required this.carbon,
    required this.aiConfidence,
    required this.spoofRisk,
    required this.verificationTag,
    required this.aiExplanation,
  });

  String get formattedDuration {
    final m = (durationSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (durationSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  IconData get modeIcon {
    switch (mode) {
      case 'walking':   return Icons.directions_walk_rounded;
      case 'cycling':   return Icons.directions_bike_rounded;
      case 'motorized': return Icons.directions_car_rounded;
      case 'bill':      return Icons.receipt_long_rounded;
      default:          return Icons.eco_rounded;
    }
  }

  Color get modeColor {
    switch (mode) {
      case 'walking':   return const Color(0xFF10B981);
      case 'cycling':   return const Color(0xFF06B6D4);
      case 'motorized': return const Color(0xFFEF4444);
      case 'bill':      return const Color(0xFFA855F7);
      default:          return const Color(0xFF10B981);
    }
  }

  String get modeEmoji {
    switch (mode) {
      case 'walking':   return '🚶';
      case 'cycling':   return '🚴';
      case 'motorized': return '🚗';
      case 'bill':      return '⚡';
      default:          return '🌿';
    }
  }

  String get modeName {
    switch (mode) {
      case 'walking':   return 'Morning Walk';
      case 'cycling':   return 'Cycling Trip';
      case 'motorized': return 'Car Trip';
      case 'bill':      return 'Electric Bill';
      default:          return 'Activity';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'mode': mode,
    'distanceKm': distanceKm,
    'durationSeconds': durationSeconds,
    'avgSpeedKmh': avgSpeedKmh,
    'maxSpeedKmh': maxSpeedKmh,
    'cadenceStepsMin': cadenceStepsMin,
    'jerkMagnitude': jerkMagnitude,
    'accelVariance': accelVariance,
    'stepCount': stepCount,
    'altitudeDeltaM': altitudeDeltaM,
    'savedKg': carbon.savedKg,
    'carEquivKg': carbon.carEquivKg,
    'yourEmissionsKg': carbon.yourEmissionsKg,
    'calsBurned': carbon.calsBurned,
    'treeDays': carbon.treeDays,
    'aiConfidence': aiConfidence,
    'spoofRisk': spoofRisk,
    'verificationTag': verificationTag,
    'aiExplanation': aiExplanation,
    'modeLabel': carbon.modeLabel,
  };

  factory VerificationSession.fromJson(Map<String, dynamic> j) {
    final savedKg = (j['savedKg'] as num).toDouble();
    return VerificationSession(
      id: j['id'] as String,
      timestamp: DateTime.parse(j['timestamp'] as String),
      mode: j['mode'] as String,
      distanceKm: (j['distanceKm'] as num).toDouble(),
      durationSeconds: j['durationSeconds'] as int,
      avgSpeedKmh: (j['avgSpeedKmh'] as num).toDouble(),
      maxSpeedKmh: (j['maxSpeedKmh'] as num).toDouble(),
      cadenceStepsMin: (j['cadenceStepsMin'] as num).toDouble(),
      jerkMagnitude: (j['jerkMagnitude'] as num).toDouble(),
      accelVariance: (j['accelVariance'] as num).toDouble(),
      stepCount: j['stepCount'] as int,
      altitudeDeltaM: (j['altitudeDeltaM'] as num).toDouble(),
      aiConfidence: (j['aiConfidence'] as num).toDouble(),
      spoofRisk: j['spoofRisk'] as String,
      verificationTag: j['verificationTag'] as String,
      aiExplanation: j['aiExplanation'] as String,
      carbon: CarbonResult(
        savedKg: savedKg,
        carEquivKg: (j['carEquivKg'] as num).toDouble(),
        yourEmissionsKg: (j['yourEmissionsKg'] as num).toDouble(),
        calsBurned: (j['calsBurned'] as num).toDouble(),
        treeDays: (j['treeDays'] as num).toDouble(),
        peakFactor: 1.0,
        confidence: (j['aiConfidence'] as num).toDouble(),
        modeLabel: j['modeLabel'] as String,
      ),
    );
  }
}

// ─── Daily CO₂ for chart ──────────────────────────────────────────
class DailyCo2 {
  final DateTime date;
  final double savedKg;
  const DailyCo2({required this.date, required this.savedKg});
}

// ─── Session Store ────────────────────────────────────────────────
class SessionStore extends ChangeNotifier {
  static final SessionStore _instance = SessionStore._();
  factory SessionStore() => _instance;
  SessionStore._();

  static const _key = 'ecosphere_sessions_v3';
  static const _maxSessions = 50;

  final List<VerificationSession> _sessions = [];
  List<VerificationSession> get sessions => List.unmodifiable(_sessions);
  List<VerificationSession> get recent => _sessions.take(10).toList();

  double get totalSavedKg =>
      _sessions.fold(0.0, (s, e) => s + e.carbon.savedKg);
  double get totalGreenKm =>
      _sessions.where((s) => s.mode == 'walking' || s.mode == 'cycling')
          .fold(0.0, (s, e) => s + e.distanceKm);
  int get totalSteps =>
      _sessions.fold(0, (s, e) => s + e.stepCount);

  List<DailyCo2> get last7Days {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final kg = _sessions.where((s) =>
          s.timestamp.year == day.year &&
          s.timestamp.month == day.month &&
          s.timestamp.day == day.day)
          .fold(0.0, (sum, e) => sum + e.carbon.savedKg);
      return DailyCo2(date: day, savedKg: kg);
    });
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) { seedDemo(); return; }
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) => VerificationSession.fromJson(e as Map<String, dynamic>))
          .toList();
      _sessions.clear();
      _sessions.addAll(list);
      notifyListeners();
    } catch (_) { seedDemo(); }
  }

  Future<void> addSession(VerificationSession s) async {
    _sessions.insert(0, s);
    if (_sessions.length > _maxSessions) _sessions.removeRange(_maxSessions, _sessions.length);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_sessions.map((s) => s.toJson()).toList()));
  }

  void seedDemo() {
    if (_sessions.isNotEmpty) return;
    final now = DateTime.now();
    _sessions.addAll([
      VerificationSession(
        id: 'demo_1', timestamp: now.subtract(const Duration(minutes: 35)),
        mode: 'walking', distanceKm: 2.4, durationSeconds: 2100,
        avgSpeedKmh: 4.1, maxSpeedKmh: 5.2, cadenceStepsMin: 112.0,
        jerkMagnitude: 2.3, accelVariance: 0.72, stepCount: 3024, altitudeDeltaM: 18,
        aiConfidence: 0.94, spoofRisk: 'Low', verificationTag: 'GPS+AI',
        aiExplanation: 'Cadence 112 spm and jerk pattern match your walking baseline (±8%). High confidence.',
        carbon: CarbonResult(
          savedKg: 0.8, carEquivKg: 0.91, yourEmissionsKg: 0.05, calsBurned: 144,
          treeDays: 36.4, peakFactor: 1.38, confidence: 0.94, modeLabel: 'Walking',
        ),
      ),
      VerificationSession(
        id: 'demo_2', timestamp: now.subtract(const Duration(days: 1)),
        mode: 'cycling', distanceKm: 5.1, durationSeconds: 1260,
        avgSpeedKmh: 14.6, maxSpeedKmh: 22.1, cadenceStepsMin: 78.0,
        jerkMagnitude: 1.8, accelVariance: 0.38, stepCount: 0, altitudeDeltaM: -42,
        aiConfidence: 0.88, spoofRisk: 'Low', verificationTag: 'GPS',
        aiExplanation: 'Speed profile and vibration consistent with cycling. Downhill bonus applied.',
        carbon: CarbonResult(
          savedKg: 1.4, carEquivKg: 1.49, yourEmissionsKg: 0.08, calsBurned: 128,
          treeDays: 63.6, peakFactor: 1.05, confidence: 0.88, modeLabel: 'Cycling',
        ),
      ),
      VerificationSession(
        id: 'demo_3', timestamp: now.subtract(const Duration(days: 5)),
        mode: 'bill', distanceKm: 0, durationSeconds: 0,
        avgSpeedKmh: 0, maxSpeedKmh: 0, cadenceStepsMin: 0, jerkMagnitude: 0,
        accelVariance: 0, stepCount: 0, altitudeDeltaM: 0,
        aiConfidence: 0.99, spoofRisk: 'None', verificationTag: 'AI',
        aiExplanation: 'AI analysed bill image. 340 kWh detected, 47% from renewables.',
        carbon: CarbonResult(
          savedKg: 12.5, carEquivKg: 0, yourEmissionsKg: 0, calsBurned: 0,
          treeDays: 568.0, peakFactor: 1.0, confidence: 0.99, modeLabel: 'Electric Bill',
        ),
      ),
    ]);
    notifyListeners();
  }
}
