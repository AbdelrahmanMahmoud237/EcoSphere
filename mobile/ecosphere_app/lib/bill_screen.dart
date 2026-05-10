import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'theme.dart';
import 'widgets.dart';
import 'app_state.dart';
import 'gemini_service.dart';
import 'session_store.dart';
import 'carbon_engine.dart';
import 'cloud_store.dart';

class BillScreen extends StatefulWidget {
  const BillScreen({super.key});
  @override
  State<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends State<BillScreen> with TickerProviderStateMixin {
  // 0=idle 1=scanning 2=result 3=error
  int _phase = 0;
  File? _pickedImage;
  BillAnalysisResult? _result;
  String _currentStep = '';

  late AnimationController _scanCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _scanLine;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _scanLine = CurvedAnimation(parent: _scanCtrl, curve: Curves.linear);
    _pulse = Tween<double>(begin: 0.97, end: 1.03).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _scanCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  // ── Image picking ─────────────────────────────────────────────────────────
  Future<void> _showPickerSheet() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 8),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Text('Choose image source', style: TextStyle(color: kText, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          ListTile(
            leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: kPurple.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.camera_alt_rounded, color: kPurple)),
            title: const Text('Take Photo', style: TextStyle(color: kText, fontWeight: FontWeight.w600)),
            subtitle: const Text('Use camera to photograph bill', style: TextStyle(color: kMuted, fontSize: 12)),
            onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
          ),
          ListTile(
            leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: kCyan.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.photo_library_rounded, color: kCyan)),
            title: const Text('Choose from Gallery', style: TextStyle(color: kText, fontWeight: FontWeight.w600)),
            subtitle: const Text('Select existing bill photo', style: TextStyle(color: kMuted, fontSize: 12)),
            onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
          ),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final xFile = await picker.pickImage(source: source, imageQuality: 85, maxWidth: 1920);
      if (xFile == null) return;

      setState(() {
        _pickedImage = File(xFile.path);
        _phase = 1;
        _currentStep = 'Reading bill layout...';
      });

      await _analyze();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open image: $e'), backgroundColor: const Color(0xFFEF4444)),
        );
      }
    }
  }

  // ── AI Analysis ──────────────────────────────────────────────────────────
  Future<void> _analyze() async {
    if (_pickedImage == null) return;

    // Step animation sequence
    final steps = ['Reading bill layout...', 'Extracting kWh usage...', 'Comparing to baseline...', 'Computing CO₂ offset...'];
    for (final step in steps) {
      if (!mounted) return;
      setState(() => _currentStep = step);
      await Future.delayed(const Duration(milliseconds: 700));
    }

    final result = await GeminiService.analyzeBill(_pickedImage!);
    if (!mounted) return;

    setState(() {
      _result = result;
      _phase = result.success ? 2 : 3;
    });

    if (result.success) {
      // Add to global AppState for dashboard widget
      AppState().addActivity(
        ActivityRecord(
          icon: Icons.receipt_long_rounded,
          color: kPurple,
          title: 'Electric Bill — ${result.month}',
          subtitle: '${result.kwhUsed.toStringAsFixed(0)} kWh · AI verified',
          impact: result.co2Label,
          tag: 'AI',
        ),
        result.co2OffsetKg,
      );

      // Persist to session store
      final session = VerificationSession(
        id: 'bill_${DateTime.now().millisecondsSinceEpoch}',
        timestamp: DateTime.now(),
        mode: 'bill',
        distanceKm: 0,
        durationSeconds: 0,
        avgSpeedKmh: 0,
        maxSpeedKmh: 0,
        cadenceStepsMin: 0,
        jerkMagnitude: 0,
        accelVariance: 0,
        stepCount: 0,
        altitudeDeltaM: 0,
        aiConfidence: result.confidence,
        spoofRisk: 'None',
        verificationTag: 'Gemini AI',
        aiExplanation: result.explanation,
        carbon: CarbonResult(
          savedKg: result.co2OffsetKg,
          carEquivKg: 0,
          yourEmissionsKg: 0,
          treeDays: result.co2OffsetKg / 0.022,
          peakFactor: 1.0,
          confidence: result.confidence,
          modeLabel: 'Electric Bill',
          calsBurned: 0,
        ),
      );
      await SessionStore().addSession(session);
      await CloudStore.syncSession(session);
    }
  }

  void _reset() => setState(() { _phase = 0; _result = null; _pickedImage = null; });

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 8),
              Row(children: [
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Energy Bill AI', style: TextStyle(color: kText, fontSize: 26, fontWeight: FontWeight.w900)),
                  SizedBox(height: 2),
                  Text('Snap your electricity bill · Gemini Vision', style: TextStyle(color: kMuted, fontSize: 13)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: kPurple.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kPurple.withValues(alpha: 0.3)),
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.auto_awesome_rounded, color: kPurple, size: 12),
                    SizedBox(width: 4),
                    Text('AI Powered', style: TextStyle(color: kPurple, fontSize: 11, fontWeight: FontWeight.bold)),
                  ]),
                ),
              ]),
              const SizedBox(height: 24),
              _viewfinderBox(),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: switch (_phase) {
                  0 => _idleButton(),
                  1 => _analysisSteps(),
                  2 => _resultCard(),
                  3 => _errorCard(),
                  _ => const SizedBox.shrink(),
                },
              ),
              const SizedBox(height: 32),
              const SectionHeader(title: 'Bill History'),
              const SizedBox(height: 12),
              _billHistoryList(),
            ]),
          ),
        ),
      ),
    );
  }

  // ── Viewfinder ────────────────────────────────────────────────────────────
  Widget _viewfinderBox() {
    return GestureDetector(
      onTap: _phase == 0 ? _showPickerSheet : null,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, child) => Transform.scale(
          scale: _phase == 0 ? _pulse.value : 1.0,
          child: child,
        ),
        child: Container(
          height: 240,
          width: double.infinity,
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: _phase == 2 ? kPrimary.withValues(alpha: 0.5)
                  : _phase == 3 ? const Color(0xFFEF4444).withValues(alpha: 0.4)
                  : _phase == 1 ? kPurple.withValues(alpha: 0.4)
                  : kBorder,
              width: _phase != 0 ? 2 : 1,
            ),
            boxShadow: _phase == 2 ? [BoxShadow(color: kPrimary.withValues(alpha: 0.1), blurRadius: 20, spreadRadius: 2)] : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(children: [
              // Show picked image as background when available
              if (_pickedImage != null)
                Positioned.fill(child: Image.file(_pickedImage!, fit: BoxFit.cover)),
              if (_pickedImage != null)
                Positioned.fill(child: Container(color: Colors.black.withValues(alpha: 0.5))),
              // Corner brackets
              ...[ Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight ]
                  .map((a) => _corner(a)),
              // Content overlay
              Center(child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: switch (_phase) {
                  0 => _idleViewfinder(),
                  1 => _scanningViewfinder(),
                  2 => _resultViewfinder(),
                  3 => _errorViewfinder(),
                  _ => const SizedBox.shrink(),
                },
              )),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _idleViewfinder() => Column(key: const ValueKey('idle'), mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: kPurple.withValues(alpha: 0.12), shape: BoxShape.circle),
      child: const Icon(Icons.document_scanner_outlined, color: kPurple, size: 36)),
    const SizedBox(height: 12),
    const Text('Tap to photograph bill', style: TextStyle(color: kSubtle, fontWeight: FontWeight.w600)),
    const SizedBox(height: 4),
    const Text('Camera or gallery · Any format', style: TextStyle(color: kMuted, fontSize: 12)),
  ]);

  Widget _scanningViewfinder() => Stack(key: const ValueKey('scan'), alignment: Alignment.center, children: [
    AnimatedBuilder(animation: _scanLine, builder: (_, __) {
      final top = _scanLine.value * 200 - 10;
      return Positioned(
        top: top, left: 20, right: 20,
        child: Container(height: 2, decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.transparent, kPurple, kCyan, Colors.transparent]),
          borderRadius: BorderRadius.circular(2),
          boxShadow: [BoxShadow(color: kCyan.withValues(alpha: 0.5), blurRadius: 8)],
        )),
      );
    }),
    Positioned(bottom: 20, child: Column(children: [
      Text(_currentStep, style: const TextStyle(color: kCyan, fontWeight: FontWeight.w600, fontSize: 13)),
      const SizedBox(height: 6),
      const SizedBox(width: 120, child: LinearProgressIndicator(color: kPurple, backgroundColor: Colors.transparent)),
    ])),
  ]);

  Widget _resultViewfinder() => Column(key: const ValueKey('result'), mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: kPrimary.withValues(alpha: 0.15), shape: BoxShape.circle),
      child: const Icon(Icons.verified_rounded, color: kPrimary, size: 40)),
    const SizedBox(height: 10),
    const Text('Bill Verified ✓', style: TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
    if (_result != null)
      Text(_result!.reductionLabel, style: const TextStyle(color: kSubtle, fontSize: 13)),
  ]);

  Widget _errorViewfinder() => Column(key: const ValueKey('error'), mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFEF4444).withValues(alpha: 0.12), shape: BoxShape.circle),
      child: const Icon(Icons.image_not_supported_rounded, color: Color(0xFFEF4444), size: 40)),
    const SizedBox(height: 10),
    const Text('Could not read bill', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold, fontSize: 16)),
    const Text('Try a clearer photo', style: TextStyle(color: kMuted, fontSize: 12)),
  ]);

  Widget _corner(Alignment alignment) {
    final isLeft = alignment == Alignment.topLeft  || alignment == Alignment.bottomLeft;
    final isTop  = alignment == Alignment.topLeft  || alignment == Alignment.topRight;
    return Positioned(
      top:    isTop  ? 12 : null, bottom: !isTop  ? 12 : null,
      left:   isLeft ? 12 : null, right:  !isLeft ? 12 : null,
      child: SizedBox(width: 24, height: 24,
        child: CustomPaint(painter: _CornerPainter(isLeft: isLeft, isTop: isTop))),
    );
  }

  // ── Bottom action area ────────────────────────────────────────────────────
  Widget _idleButton() => SizedBox(
    key: const ValueKey('btn'),
    width: double.infinity,
    child: ElevatedButton.icon(
      onPressed: _showPickerSheet,
      icon: const Icon(Icons.camera_alt_rounded),
      label: const Text('Scan Bill with AI'),
      style: ElevatedButton.styleFrom(
        backgroundColor: kPurple,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
    ),
  );

  Widget _analysisSteps() {
    final steps = ['Reading bill layout...', 'Extracting kWh usage...', 'Comparing to baseline...', 'Computing CO₂ offset...'];
    return Column(
      key: const ValueKey('steps'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: steps.asMap().entries.map((e) {
        final done = steps.indexOf(_currentStep) > e.key;
        final active = _currentStep == e.value;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: done ? kPrimary.withValues(alpha: 0.07) : kCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: done ? kPrimary.withValues(alpha: 0.3) : active ? kPurple.withValues(alpha: 0.3) : kBorder),
          ),
          child: Row(children: [
            SizedBox(width: 18, height: 18, child: done
                ? const Icon(Icons.check_circle_rounded, color: kPrimary, size: 18)
                : active
                    ? CircularProgressIndicator(strokeWidth: 2, color: kPurple)
                    : const Icon(Icons.circle_outlined, color: kBorder, size: 18)),
            const SizedBox(width: 12),
            Text(e.value, style: TextStyle(
              color: done ? kPrimary : active ? kSubtle : kMuted,
              fontSize: 13,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            )),
          ]),
        );
      }).toList(),
    );
  }

  Widget _resultCard() {
    final r = _result!;
    final isReduction = r.reductionPercent < 0;
    return Container(
      key: const ValueKey('result_card'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [kPrimary.withValues(alpha: 0.10), kCyan.withValues(alpha: 0.05)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kPrimary.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.verified_rounded, color: kPrimary, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text('${r.month} — Verified', style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold))),
          GestureDetector(onTap: _reset, child: const Icon(Icons.refresh_rounded, color: kMuted, size: 20)),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          _statPill('${r.kwhUsed.toStringAsFixed(0)} kWh', 'Usage', kCyan),
          const SizedBox(width: 10),
          _statPill(r.reductionLabel, 'Change', isReduction ? kPrimary : const Color(0xFFEF4444)),
          const SizedBox(width: 10),
          _statPill(r.co2Label, 'CO₂', kGold),
        ]),
        const SizedBox(height: 14),
        // AI explanation
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorder)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.auto_awesome_rounded, color: kPurple, size: 14),
            const SizedBox(width: 8),
            Expanded(child: Text(r.explanation, style: const TextStyle(color: kSubtle, fontSize: 12, height: 1.5))),
          ]),
        ),
        const SizedBox(height: 12),
        // Confidence bar
        Row(children: [
          const Text('AI Confidence', style: TextStyle(color: kMuted, fontSize: 11)),
          const Spacer(),
          Text('${(r.confidence * 100).toInt()}%', style: const TextStyle(color: kSubtle, fontSize: 11, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: r.confidence,
            backgroundColor: kBorder,
            valueColor: AlwaysStoppedAnimation(r.confidence > 0.7 ? kPrimary : kGold),
            minHeight: 6,
          ),
        ),
      ]),
    );
  }

  Widget _errorCard() => Container(
    key: const ValueKey('error_card'),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFFEF4444).withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.25)),
    ),
    child: Column(children: [
      const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 32),
      const SizedBox(height: 8),
      Text(_result?.error ?? 'Analysis failed', style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w600), textAlign: TextAlign.center),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, child: OutlinedButton.icon(
        onPressed: _reset,
        icon: const Icon(Icons.refresh_rounded, size: 16),
        label: const Text('Try Again'),
        style: OutlinedButton.styleFrom(foregroundColor: kSubtle, side: const BorderSide(color: kBorder)),
      )),
    ]),
  );

  Widget _statPill(String val, String label, Color c) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(color: c.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: c.withValues(alpha: 0.2))),
    child: Column(children: [
      Text(val, style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 13), textAlign: TextAlign.center),
      Text(label, style: const TextStyle(color: kMuted, fontSize: 10), textAlign: TextAlign.center),
    ]),
  ));

  Widget _billHistoryList() {
    final sessions = SessionStore().sessions.where((s) => s.mode == 'bill').take(10).toList();
    if (sessions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorder)),
        child: const Center(child: Text('No bills scanned yet', style: TextStyle(color: kMuted, fontSize: 13))),
      );
    }
    return Column(children: sessions.map((s) => _historyTile(s)).toList());
  }

  Widget _historyTile(VerificationSession s) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorder)),
    child: Row(children: [
      Container(padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: kPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: const Icon(Icons.electric_bolt_rounded, color: kPrimary, size: 18)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.aiExplanation.length > 50 ? '${s.aiExplanation.substring(0, 50)}…' : s.aiExplanation,
            style: const TextStyle(color: kText, fontWeight: FontWeight.w600, fontSize: 13)),
        Text('${s.timeAgo} · ${s.carbon.savedKg.toStringAsFixed(2)} kg CO₂', style: const TextStyle(color: kMuted, fontSize: 11)),
      ])),
      const SizedBox(width: 8),
      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: kPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
        child: Text('${(s.aiConfidence * 100).toInt()}%', style: const TextStyle(color: kPrimary, fontSize: 11, fontWeight: FontWeight.bold))),
    ]),
  );
}

class _CornerPainter extends CustomPainter {
  final bool isLeft, isTop;
  _CornerPainter({required this.isLeft, required this.isTop});
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = kCyan..strokeWidth = 2..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final x = isLeft ? 0.0 : size.width;
    final y = isTop ? 0.0 : size.height;
    final dx = isLeft ? size.width : -size.width;
    final dy = isTop ? size.height : -size.height;
    canvas.drawLine(Offset(x, y), Offset(x + dx, y), p);
    canvas.drawLine(Offset(x, y), Offset(x, y + dy), p);
  }
  @override
  bool shouldRepaint(_) => false;
}
