import 'motion_engine.dart';

// ─── Result Object ────────────────────────────────────────────

class CarbonResult {
  final double savedKg;           // CO₂ saved vs driving
  final double carEquivKg;        // what a car would have emitted
  final double yourEmissionsKg;   // your human-powered emissions
  final double treeDays;          // days a tree takes to absorb this
  final double peakFactor;        // peak-hour congestion multiplier
  final double confidence;        // from motion engine
  final String modeLabel;
  final double calsBurned;        // estimated human calories

  const CarbonResult({
    required this.savedKg,
    required this.carEquivKg,
    required this.yourEmissionsKg,
    required this.treeDays,
    required this.peakFactor,
    required this.confidence,
    required this.modeLabel,
    required this.calsBurned,
  });

  static const zero = CarbonResult(
    savedKg: 0, carEquivKg: 0, yourEmissionsKg: 0,
    treeDays: 0, peakFactor: 1, confidence: 0,
    modeLabel: '-', calsBurned: 0,
  );

  /// Net offset displayed to user (confidence-weighted)
  double get verifiedSavedKg => savedKg * confidence;

  String get treeDaysLabel {
    if (treeDays < 1) return '${(treeDays * 24).toStringAsFixed(1)}h tree-work';
    return '${treeDays.toStringAsFixed(1)} tree-days';
  }
}

// ─── Carbon Engine ────────────────────────────────────────────

class CarbonEngine {
  // ── Emission factors (kg CO₂ per km) ─────────────────────
  // Source: IPCC / UK Dept. for Transport averages
  static const _carAvgKgPerKm      = 0.171;  // average petrol car
  static const _walkKgPerKm        = 0.021;  // food calories → CO₂
  static const _cycleKgPerKm       = 0.016;  // bike manufacture + food

  // Calorie burn (kcal per km)
  static const _walkCalPerKm       = 60.0;
  static const _cycleCalPerKm      = 25.0;

  // ── Time-of-day peak multiplier ───────────────────────────
  // Rush hour congestion means each car km emits MORE
  double _peakMultiplier(DateTime t) {
    final h = t.hour;
    if ((h >= 7 && h <= 9) || (h >= 17 && h <= 19)) return 1.38;
    if (h >= 10 && h <= 16) return 1.05;
    return 0.88; // night / early morning
  }

  // ── Speed consistency bonus ───────────────────────────────
  // Steady speed = more efficient human locomotion
  double _speedConsistencyFactor(double avgSpeed, double maxSpeed) {
    if (maxSpeed <= 0) return 1.0;
    final consistency = (avgSpeed / maxSpeed).clamp(0.6, 1.0);
    return 0.9 + 0.1 * consistency;
  }

  // ── Main calculation ─────────────────────────────────────
  CarbonResult calculate({
    required double distanceKm,
    required String mode,
    required MotionConfidence confidence,
    required DateTime sessionStart,
    required double avgSpeedKmh,
    required double maxSpeedKmh,
  }) {
    if (distanceKm <= 0 || (mode != 'walking' && mode != 'cycling' && mode != 'motorized')) {
      return CarbonResult.zero;
    }

    final peakFactor  = _peakMultiplier(sessionStart);
    final speedFactor = _speedConsistencyFactor(avgSpeedKmh, maxSpeedKmh);

    // Car would have taken: distanceKm at peak-hour emission rate
    final carKg = distanceKm * _carAvgKgPerKm * peakFactor;

    // Your actual footprint
    double yourKg = 0.0;
    double cals = 0.0;
    
    if (mode == 'walking') {
       yourKg = distanceKm * _walkKgPerKm;
       cals = distanceKm * _walkCalPerKm;
    } else if (mode == 'cycling') {
       yourKg = distanceKm * _cycleKgPerKm;
       cals = distanceKm * _cycleCalPerKm;
    } else if (mode == 'motorized') {
       yourKg = carKg; // You are generating car emissions
    }

    // Raw savings
    final rawSaved = (carKg - yourKg) * speedFactor;

    // Confidence numeric mapping
    double confScore = 1.0;
    if (confidence == MotionConfidence.low) confScore = 0.5;
    if (confidence == MotionConfidence.spoofed) confScore = 0.0;

    // Confidence-weighted final saving
    final savedKg = rawSaved.clamp(0.0, double.infinity);

    // A tree absorbs ≈ 22 g CO₂/day
    final treeDays = savedKg / 0.022;

    return CarbonResult(
      savedKg: savedKg,
      carEquivKg: carKg,
      yourEmissionsKg: yourKg,
      treeDays: treeDays,
      peakFactor: peakFactor,
      confidence: confScore,
      modeLabel: mode == 'walking' ? 'Walking' : mode == 'cycling' ? 'Cycling' : 'Driving',
      calsBurned: cals,
    );
  }
}
