import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

enum MotionConfidence { high, low, spoofed }

class MotionEngine {
  StreamSubscription<UserAccelerometerEvent>? _accelSub;
  
  // Rolling window of magnitudes to smooth out spikes
  final List<double> _magnitudes = [];
  final int _windowSize = 20; // roughly 1-2 seconds of data depending on sample rate
  
  double _currentMagnitude = 0.0;
  double _avgMagnitude = 0.0;
  bool _isMoving = false;

  void start() {
    _magnitudes.clear();
    _accelSub = userAccelerometerEventStream(samplingPeriod: const Duration(milliseconds: 100)).listen((event) {
      // Calculate vector magnitude (excluding gravity since we use UserAccelerometerEvent)
      double mag = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      
      _magnitudes.add(mag);
      if (_magnitudes.length > _windowSize) {
        _magnitudes.removeAt(0);
      }
      
      _currentMagnitude = mag;
      _avgMagnitude = _magnitudes.reduce((a, b) => a + b) / _magnitudes.length;
      
      // Simple threshold for "physical movement" vs "resting/smooth transport"
      // Walking typically creates magnitudes > 1.5 - 2.0
      _isMoving = _avgMagnitude > 1.2;
    });
  }

  void stop() {
    _accelSub?.cancel();
    _accelSub = null;
    _magnitudes.clear();
    _currentMagnitude = 0.0;
    _avgMagnitude = 0.0;
    _isMoving = false;
  }

  /// Evaluates the movement based on GPS speed (km/h) and accelerometer data.
  /// Returns the adjusted mode and confidence.
  (String mode, MotionConfidence confidence) evaluate(double speedKmh) {
    if (speedKmh < 0.5) return ('idle', MotionConfidence.high);

    if (speedKmh < 8) {
      // Walking speed
      if (!_isMoving && _avgMagnitude < 0.5) {
        // Speed says walking, but phone is perfectly still -> Spoofed!
        return ('spoofed', MotionConfidence.spoofed);
      }
      return ('walking', MotionConfidence.high);
    } 
    
    if (speedKmh < 25) {
      // Cycling speed
      if (!_isMoving && _avgMagnitude < 0.5) {
         return ('spoofed', MotionConfidence.spoofed);
      }
      return ('cycling', _avgMagnitude > 1.0 ? MotionConfidence.high : MotionConfidence.low);
    }
    
    // Motorized speed
    return ('motorized', MotionConfidence.high);
  }

  double get currentMagnitude => _currentMagnitude;
  double get averageMagnitude => _avgMagnitude;
}
