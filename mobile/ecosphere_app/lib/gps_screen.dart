import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'theme.dart';
import 'painters.dart';
import 'widgets.dart';
import 'app_state.dart';
import 'session_store.dart';
import 'cloud_store.dart';
import 'carbon_engine.dart';

class GpsScreen extends StatefulWidget {
  const GpsScreen({super.key});
  @override
  State<GpsScreen> createState() => _GpsScreenState();
}

class _GpsScreenState extends State<GpsScreen> with TickerProviderStateMixin {
  double _speed = 0;
  double _distanceM = 0;
  double _motorizedDistanceM = 0;
  int _seconds = 0;
  bool _isTracking = false;
  String _mode = 'idle'; // idle | walking | cycling | motorized | spoofed
  double _aiConfidence = 0.0;

  StreamSubscription<Map<String, dynamic>?>? _serviceSub;

  late AnimationController _rippleCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _ripple;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _rippleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
    _pulseCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
    _ripple = CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut);
    _pulse  = Tween<double>(begin: 0.97, end: 1.03).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _checkServiceStatus();
  }

  Future<void> _checkServiceStatus() async {
    final service = FlutterBackgroundService();
    bool isRunning = await service.isRunning();
    if (isRunning) {
      setState(() => _isTracking = true);
      _listenToService(service);
    }
  }

  void _listenToService(FlutterBackgroundService service) {
    _serviceSub = service.on('update').listen((data) {
      if (data == null) return;
      if (!mounted) return;
      setState(() {
        _speed = data['speed'] ?? 0.0;
        _distanceM = data['distanceM'] ?? 0.0;
        _motorizedDistanceM = data['motorizedDistanceM'] ?? 0.0;
        _seconds = data['seconds'] ?? 0;
        _mode = data['mode'] ?? 'idle';
        _aiConfidence = data['aiConfidence'] ?? 0.0;
      });
    });
  }

  @override
  void dispose() {
    _serviceSub?.cancel();
    _rippleCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  // ── Mode helpers ──────────────────────────────────────────
  String get _modeLabel {
    switch (_mode) {
      case 'walking':   return '🚶 Walking Detected';
      case 'cycling':   return '🚴 Cycling Detected';
      case 'motorized': return '🚗 Motorized — Emitting CO₂';
      case 'spoofed':   return '⚠️ Spoofing Detected';
      default:          return _isTracking ? '📍 Stationary' : 'Tap to start';
    }
  }

  Color get _modeColor {
    switch (_mode) {
      case 'walking':
      case 'cycling':   return kPrimary;
      case 'motorized': return kDanger;
      case 'spoofed':   return kGold;
      default:          return _isTracking ? kCyan : kMuted;
    }
  }

  double get _co2Earned => (_distanceM / 1000) * 0.21;
  double get _co2Emitted => (_motorizedDistanceM / 1000) * 0.12; // ~120g CO2/km for avg car

  String get _formattedTime {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── Request notification permission (Android 13+) ────────
  Future<bool> _requestNotificationPermission() async {
    final plugin = FlutterLocalNotificationsPlugin();
    final android = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    final granted = await android.requestNotificationsPermission();
    return granted ?? false;
  }

  // ── Tracking toggle ───────────────────────────────────────
  Future<void> _toggle() async {
    HapticFeedback.mediumImpact();
    final service = FlutterBackgroundService();

    if (_isTracking) {
      service.invoke('stopService');
      _serviceSub?.cancel();
      
      // Save to global state if we actually tracked some distance
      if (_distanceM > 10) { 
        final km = _distanceM / 1000;
        AppState().addActivity(
          ActivityRecord(
            icon: Icons.directions_walk_rounded, 
            color: kPrimary,
            title: 'GPS Session',
            subtitle: '${km.toStringAsFixed(2)} km · Just now',
            impact: '+${_co2Earned.toStringAsFixed(2)} kg',
            tag: 'GPS',
          ),
          _co2Earned,
          km,
        );
        
        final session = VerificationSession(
          id: 'gps_${DateTime.now().millisecondsSinceEpoch}',
          timestamp: DateTime.now(),
          mode: _mode,
          distanceKm: km,
          durationSeconds: _seconds,
          avgSpeedKmh: (km / (_seconds / 3600)).isFinite ? (km / (_seconds / 3600)) : 0,
          maxSpeedKmh: 0,
          cadenceStepsMin: 0,
          jerkMagnitude: 0,
          accelVariance: 0,
          stepCount: 0,
          altitudeDeltaM: 0,
          aiConfidence: _aiConfidence,
          spoofRisk: 'None',
          verificationTag: 'AI GPS',
          aiExplanation: 'Verified movement via GPS and sensors.',
          carbon: CarbonResult(
            savedKg: _co2Earned,
            carEquivKg: _co2Emitted,
            yourEmissionsKg: _co2Emitted,
            treeDays: _co2Earned / 0.022,
            peakFactor: 1.0,
            confidence: _aiConfidence,
            modeLabel: _mode,
            calsBurned: 0,
          ),
        );
        await SessionStore().addSession(session);
        await CloudStore.syncSession(session);
      }
      
      setState(() { _isTracking = false; _speed = 0; _mode = 'idle'; _aiConfidence = 0.0; _distanceM = 0; _motorizedDistanceM = 0; _seconds = 0; });
    } else {
      // 1. Request notification permission (Android 13+ / API 33+)
      final notifGranted = await _requestNotificationPermission();
      if (!notifGranted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Notification permission needed to show tracking status.'),
          backgroundColor: Color(0xFFEF4444),
        ));
        // We still allow tracking, but warn the user
      }

      // 2. Request location permission
      final perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;
      
      setState(() { _isTracking = true; });
      await service.startService();
      _listenToService(service);
    }
  }

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(children: [
            _header(),
            const SizedBox(height: 8),
            _gaugeSection(),
            const SizedBox(height: 20),
            _modeChip(),
            const SizedBox(height: 28),
            _statsRow(),
            const SizedBox(height: 40),
            _trackButton(),
            const SizedBox(height: 36),
            if (_isTracking && _co2Earned > 0) _earningBanner(),
            const SizedBox(height: 32),
          ]),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('GPS Verification', style: TextStyle(color: kText, fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Row(children: [
            if (_isTracking) ...[
              PulsingDot(color: kPrimary),
              const SizedBox(width: 6),
              Text('Live · $_formattedTime', style: const TextStyle(color: kPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
            ] else
              const Text('Ready to track', style: TextStyle(color: kMuted, fontSize: 13)),
          ]),
        ]),
        const Spacer(),
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _isTracking ? kPrimary.withOpacity(0.12) : kSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _isTracking ? kPrimary.withOpacity(0.5) : kBorder),
          ),
          child: Text(_isTracking ? 'ACTIVE' : 'OFFLINE',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _isTracking ? kPrimary : kMuted)),
        ),
      ]),
    );
  }

  Widget _gaugeSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Stack(alignment: Alignment.center, children: [
        // Ripple rings
        if (_isTracking)
          AnimatedBuilder(animation: _ripple, builder: (_, __) {
            final s = 0.6 + _ripple.value * 0.45;
            return Container(
              width: 300 * s, height: 300 * s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _modeColor.withOpacity((1 - _ripple.value) * 0.25),
                  width: 2,
                ),
              ),
            );
          }),
        // Speedometer
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, child) => Transform.scale(scale: _isTracking ? _pulse.value : 1.0, child: child),
          child: SizedBox(
            width: 280, height: 280,
            child: CustomPaint(
              painter: SpeedometerPainter(speed: _speed, maxSpeed: 30, activeColor: _modeColor),
              child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _speed),
                  duration: const Duration(milliseconds: 300),
                  builder: (_, v, __) => Text(
                    v.toStringAsFixed(1),
                    style: TextStyle(color: _modeColor, fontSize: 62, fontWeight: FontWeight.w900, height: 1.0),
                  ),
                ),
                const Text('KM/H', style: TextStyle(color: kMuted, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 3)),
              ])),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _modeChip() {
    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: FadeTransition(opacity: anim, child: child)),
          child: Container(
            key: ValueKey(_mode),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
            decoration: BoxDecoration(
              color: _modeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: _modeColor.withOpacity(0.35)),
            ),
            child: Text(_modeLabel, style: TextStyle(color: _modeColor, fontWeight: FontWeight.bold, fontSize: 15)),
          ),
        ),
        if (_isTracking && _mode != 'idle') ...[
          const SizedBox(height: 8),
          Text('AI Confidence: ${(_aiConfidence * 100).toInt()}%', style: TextStyle(color: kSubtle, fontSize: 12, fontWeight: FontWeight.w600)),
        ]
      ],
    );
  }

  Widget _statsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: [
        _statBox('${(_distanceM / 1000).toStringAsFixed(2)}', 'km', kPrimary, Icons.route_rounded),
        const SizedBox(width: 8),
        _statBox(_formattedTime, 'time', kCyan, Icons.timer_rounded),
        const SizedBox(width: 8),
        _statBox('+${_co2Earned.toStringAsFixed(2)}', 'kg offset', kGold, Icons.eco_rounded),
        const SizedBox(width: 8),
        _statBox('-${_co2Emitted.toStringAsFixed(2)}', 'kg emitted', kDanger, Icons.cloud_off_rounded),
      ]),
    );
  }

  Widget _statBox(String val, String unit, Color c, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.withOpacity(0.2)),
        ),
        child: Column(children: [
          Icon(icon, color: c, size: 18),
          const SizedBox(height: 6),
          Text(val, style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 18)),
          Text(unit, style: const TextStyle(color: kMuted, fontSize: 11)),
        ]),
      ),
    );
  }

  Widget _trackButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: _toggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            gradient: _isTracking
                ? LinearGradient(colors: [kDanger.withOpacity(0.2), kDanger.withOpacity(0.1)])
                : const LinearGradient(colors: [kPrimary, Color(0xFF059669)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _isTracking ? kDanger.withOpacity(0.5) : Colors.transparent),
            boxShadow: _isTracking ? [] : [BoxShadow(color: kPrimary.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(_isTracking ? Icons.stop_rounded : Icons.play_arrow_rounded, color: _isTracking ? kDanger : Colors.white, size: 22),
            const SizedBox(width: 10),
            Text(_isTracking ? 'Stop & Save Session' : 'Start Green Tracking',
                style: TextStyle(color: _isTracking ? kDanger : Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ]),
        ),
      ),
    );
  }

  Widget _earningBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kGold.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kGold.withOpacity(0.3)),
        ),
        child: Row(children: [
          const Text('⚡', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Earning in real-time!', style: TextStyle(color: kGold, fontWeight: FontWeight.bold)),
            Text('+${_co2Earned.toStringAsFixed(2)} kg CO₂ offset so far', style: const TextStyle(color: kSubtle, fontSize: 12)),
          ])),
        ]),
      ),
    );
  }
}
