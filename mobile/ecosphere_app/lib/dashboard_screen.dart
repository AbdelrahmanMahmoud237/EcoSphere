import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';
import 'painters.dart';
import 'app_state.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  late AnimationController _entranceCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();
    _fadeAnim  = CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() { _entranceCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _header()),
            SliverToBoxAdapter(child: _co2Hero()),
            SliverToBoxAdapter(child: _quickStats()),
            SliverToBoxAdapter(child: _sectionLabel('Recent Verifications')),
            ValueListenableBuilder<List<ActivityRecord>>(
              valueListenable: AppState().activities,
              builder: (context, activities, child) {
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final act = activities[index];
                        return ActivityTile(
                          icon: act.icon,
                          color: act.color,
                          title: act.title,
                          subtitle: act.subtitle,
                          impact: act.impact,
                          tag: act.tag,
                        );
                      },
                      childCount: activities.length,
                    ),
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Good morning 🌿', style: TextStyle(color: kMuted, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 2),
          const Text('Eco Warrior', style: TextStyle(color: kText, fontSize: 28, fontWeight: FontWeight.w900, height: 1.1)),
        ])),
        // Level badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [kGold, Color(0xFFD97706)]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: kGold.withOpacity(0.35), blurRadius: 12, spreadRadius: 1)],
          ),
          child: const Row(children: [
            Icon(Icons.bolt_rounded, color: Colors.white, size: 14),
            SizedBox(width: 4),
            Text('Level 12', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }

  Widget _co2Hero() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF064E3B), Color(0xFF065F46), Color(0xFF047857)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 12))],
        ),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Total CO₂ Offset', style: TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5)),
            const SizedBox(height: 6),
            ValueListenableBuilder<double>(
              valueListenable: AppState().totalCo2Offset,
              builder: (context, value, child) {
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: value),
                  duration: const Duration(milliseconds: 1600),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => RichText(text: TextSpan(children: [
                    TextSpan(text: v.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 54, fontWeight: FontWeight.w900, height: 1.0)),
                    const TextSpan(text: ' kg', style: TextStyle(color: Colors.white60, fontSize: 20, fontWeight: FontWeight.w500)),
                  ])),
                );
              },
            ),
            const SizedBox(height: 14),
            Wrap(spacing: 8, children: [
              _pill('🏆 Top 5%'),
              _pill('🌍 This Month'),
            ]),
          ])),
          const SizedBox(width: 16),
          SizedBox(width: 90, height: 90,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 0.72),
              duration: const Duration(milliseconds: 1800),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => CustomPaint(
                painter: RingPainter(progress: v, color: Colors.white, bgColor: Colors.white.withOpacity(0.15), strokeWidth: 10),
                child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('${(v * 100).toInt()}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22)),
                  const Text('goal', style: TextStyle(color: Colors.white60, fontSize: 10)),
                ])),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
  );

  Widget _quickStats() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(children: [
        ValueListenableBuilder<double>(
          valueListenable: AppState().totalKm,
          builder: (context, value, child) => StatChip(
            value: value >= 1000 ? '${(value / 1000).toStringAsFixed(1)}k' : value.toStringAsFixed(1),
            label: 'Green Km',
            icon: Icons.directions_walk_rounded,
            color: kPrimary,
          ),
        ),
        const SizedBox(width: 10),
        const StatChip(value: '7 days', label: 'Streak', icon: Icons.local_fire_department_rounded, color: kGold),
        const SizedBox(width: 10),
        const StatChip(value: '#42', label: 'Global Rank', icon: Icons.leaderboard_rounded, color: kCyan),
      ]),
    );
  }

  Widget _sectionLabel(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
    child: Text(t, style: const TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.bold)),
  );
}
