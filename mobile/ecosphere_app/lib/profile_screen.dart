import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';
import 'painters.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _hero(),
            _rankCard(),
            _impactStats(),
            _achievements(),
            const SizedBox(height: 32),
          ]),
        ),
      ),
    );
  }

  Widget _hero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [kSurface, kBg],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(children: [
        // Avatar ring
        Stack(alignment: Alignment.center, children: [
          SizedBox(width: 100, height: 100,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 0.85),
              duration: const Duration(milliseconds: 1600),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => CustomPaint(
                painter: RingPainter(progress: v, color: kGold, bgColor: kBorder, strokeWidth: 5),
              ),
            ),
          ),
          CircleAvatar(
            radius: 40,
            backgroundColor: kPrimary.withOpacity(0.15),
            child: const Text('EW', style: TextStyle(color: kPrimary, fontSize: 22, fontWeight: FontWeight.w900)),
          ),
        ]),
        const SizedBox(height: 16),
        const Text('Eco Warrior', style: TextStyle(color: kText, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: kGold.withOpacity(0.12), borderRadius: BorderRadius.circular(20), border: Border.all(color: kGold.withOpacity(0.3))),
            child: const Text('⚡ Level 12', style: TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: kPrimary.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: kPrimary.withOpacity(0.25))),
            child: const Text('🌍 Planet Hero', style: TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ]),
      ]),
    );
  }

  Widget _rankCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF1E1B4B), Color(0xFF1E3A5F)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kCyan.withOpacity(0.2)),
          boxShadow: [BoxShadow(color: kCyan.withOpacity(0.1), blurRadius: 20)],
        ),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('GLOBAL RANK', style: TextStyle(color: kSubtle, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 200, end: 42),
              duration: const Duration(milliseconds: 1400),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Text('#${v.toInt()}', style: const TextStyle(color: kText, fontSize: 44, fontWeight: FontWeight.w900, height: 1.0)),
            ),
            const SizedBox(height: 6),
            const Text('of 12,400 eco warriors', style: TextStyle(color: kMuted, fontSize: 13)),
          ])),
          const SizedBox(width: 16),
          Column(children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [kCyan.withOpacity(0.3), kCyan.withOpacity(0.1)]),
                border: Border.all(color: kCyan.withOpacity(0.4), width: 2),
              ),
              child: const Center(child: Text('🏅', style: TextStyle(fontSize: 28))),
            ),
            const SizedBox(height: 8),
            const Text('Top 1%', style: TextStyle(color: kCyan, fontWeight: FontWeight.bold, fontSize: 12)),
          ]),
        ]),
      ),
    );
  }

  Widget _impactStats() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(title: 'Total Impact'),
        const SizedBox(height: 14),
        Row(children: const [
          StatChip(value: '24.5', label: 'kg CO₂', icon: Icons.eco_rounded, color: kPrimary),
          SizedBox(width: 10),
          StatChip(value: '12.4k', label: 'Km Green', icon: Icons.directions_bike_rounded, color: kCyan),
          SizedBox(width: 10),
          StatChip(value: '1.2', label: 'Trees Saved', icon: Icons.park_rounded, color: kGold),
        ]),
      ]),
    );
  }

  Widget _achievements() {
    final badges = [
      {'emoji': '🌱', 'label': 'First Step',   'sub': 'Logged first walk',    'color': kPrimary},
      {'emoji': '🚴', 'label': 'Cyclist',      'sub': '50 km cycled',         'color': kCyan},
      {'emoji': '⚡', 'label': 'Bill Buster',  'sub': 'First bill verified',  'color': kPurple},
      {'emoji': '🔥', 'label': 'Streak King',  'sub': '7 day streak',         'color': kGold},
      {'emoji': '🏆', 'label': 'Top 5%',       'sub': 'Global leaderboard',   'color': kGold},
      {'emoji': '🌍', 'label': 'Planet Hero',  'sub': '20+ kg offset',        'color': kPrimary},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(title: 'Achievements'),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.9),
          itemCount: badges.length,
          itemBuilder: (_, i) {
            final b = badges[i];
            final color = b['color'] as Color;
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 400 + i * 100),
              curve: Curves.easeOutBack,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                decoration: BoxDecoration(
                  color: kCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withOpacity(0.2)),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(b['emoji'] as String, style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 6),
                  Text(b['label'] as String, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center),
                  Text(b['sub'] as String, style: const TextStyle(color: kMuted, fontSize: 10), textAlign: TextAlign.center),
                ]),
              ),
            );
          },
        ),
      ]),
    );
  }
}
