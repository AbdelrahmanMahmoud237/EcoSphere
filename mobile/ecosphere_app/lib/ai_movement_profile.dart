import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class AIMovementProfile {
  // Config
  static const int _bufferSize = 50; // roughly 1-2 seconds of data
  static const double _walkingVarianceThreshold = 0.5;
  static const double _cyclingVarianceThreshold = 0.15;
  
  final List<double> _accelMagnitudes = [];
  StreamSubscription<UserAccelerometerEvent>? _sensorSub;
  
  // State
  double currentVariance = 0.0;
  double confidenceScore = 0.0; // 0.0 to 1.0
  String spoofRisk = 'Low';
  
  // We'll keep the last 50 magnitudes to show as a waveform
  List<double> get waveform => List.unmodifiable(_accelMagnitudes);

  void startListening() {
    _sensorSub = userAccelerometerEventStream(
        samplingPeriod: const Duration(milliseconds: 40)).listen((event) {
      // Calculate magnitude (excluding gravity since we use userAccelerometer)
      final magnitude = sqrt(pow(event.x, 2) + pow(event.y, 2) + pow(event.z, 2));
      
      _accelMagnitudes.add(magnitude);
      if (_accelMagnitudes.length > _bufferSize) {
        _accelMagnitudes.removeAt(0);
      }
      
      _calculateVariance();
    });
  }

  void stopListening() {
    _sensorSub?.cancel();
    _accelMagnitudes.clear();
  }

  void _calculateVariance() {
    if (_accelMagnitudes.isEmpty) return;
    
    double sum = _accelMagnitudes.reduce((a, b) => a + b);
    double mean = sum / _accelMagnitudes.length;
    
    double squaredDiffSum = _accelMagnitudes.fold(0.0, (acc, val) => acc + pow(val - mean, 2));
    currentVariance = squaredDiffSum / _accelMagnitudes.length;
  }

  // Called periodically from GPS screen to update AI state based on combined data
  void analyzeMovement(double speedKmh) {
    // Basic heuristic AI
    
    if (speedKmh < 0.5) {
      if (currentVariance > _walkingVarianceThreshold * 2) {
        spoofRisk = 'High (Shaking)';
        confidenceScore = 0.1;
      } else {
        spoofRisk = 'Low';
        confidenceScore = 0.9; // Confident they are standing still
      }
    } else if (speedKmh >= 0.5 && speedKmh < 10) {
      // Walking speed range
      if (currentVariance >= _walkingVarianceThreshold) {
        spoofRisk = 'Low';
        confidenceScore = min(1.0, 0.7 + (currentVariance / 10)); 
      } else {
        // Moving slow but too smooth (e.g. slow car or scooter)
        spoofRisk = 'Medium (Too Smooth)';
        confidenceScore = max(0.0, 0.5 - (1/currentVariance)); 
      }
    } else if (speedKmh >= 10 && speedKmh < 25) {
      // Cycling speed range
      if (currentVariance >= _cyclingVarianceThreshold && currentVariance < _walkingVarianceThreshold * 3) {
        spoofRisk = 'Low';
        confidenceScore = 0.85;
      } else {
        spoofRisk = 'Medium (Car/Scooter?)';
        confidenceScore = 0.4;
      }
    } else {
      // Motorized speed
      if (currentVariance > _walkingVarianceThreshold) {
         // Moving fast but very bumpy (could be rough road or spoofing)
         spoofRisk = 'Medium';
         confidenceScore = 0.6; // We know it's motorized, but anomaly in bounce
      } else {
        spoofRisk = 'Low';
        confidenceScore = 0.95; // Confident it's a smooth motorized ride
      }
    }
  }
}
