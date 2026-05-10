import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';
import 'painters.dart';
import 'cloud_store.dart';
import 'auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  CloudProfile? _profile;
  Set<String> _achievements = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final p = await CloudStore.fetchProfile();
    final a = await CloudStore.fetchAchievements();
    if (mounted) {
      setState(() {
        _profile = p;
        _achievements = a;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: _loading 
          ? const Center(child: CircularProgressIndicator(color: kPrimary))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _hero(),
                _rankCard(),
                _impactStats(),
                _achievementsGrid(),
                const SizedBox(height: 32),
                Center(
                  child: TextButton.icon(
                    onPressed: () async {
                      await AuthService.signOut();
                    }, 
                    icon: const Icon(Icons.logout_rounded, color: kMuted),
                    label: const Text('Sign Out', style: TextStyle(color: kMuted)),
                  ),
                ),
                const SizedBox(height: 32),
              ]),
            ),
      ),
    );
  }

  Widget _hero() {
    final username = _profile?.username ?? 'Eco Warrior';
    final initials = _profile?.initials ?? 'EW';
    final level = _profile?.level ?? 1;

    // Calculate progress to next level
    final xp = _profile?.xp ?? 0;
    final currentLevelBaseXp = (level - 1) * 100;
    final nextLevelXp = level * 100;
    final progress = (xp - currentLevelBaseXp) / 100.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 32),
      decoration: const BoxDecoration(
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
              tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 1600),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => CustomPaint(
                painter: RingPainter(progress: v, color: kGold, bgColor: kBorder, strokeWidth: 5),
              ),
            ),
          ),
          CircleAvatar(
            radius: 40,
            backgroundColor: kPrimary.withValues(alpha: 0.15),
            child: Text(initials, style: const TextStyle(color: kPrimary, fontSize: 22, fontWeight: FontWeight.w900)),
          ),
        ]),
        const SizedBox(height: 16),
        Text(username, style: const TextStyle(color: kText, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: kGold.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20), border: Border.all(color: kGold.withValues(alpha: 0.3))),
            child: Text('⚡ Level $level', style: const TextStyle(color: kGold, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: kPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: kPrimary.withValues(alpha: 0.25))),
            child: Text('${xp} XP', style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ]),
      ]),
    );
  }

  Widget _rankCard() {
    final rank = _profile?.globalRank ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF1E1B4B), Color(0xFF1E3A5F)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kCyan.withValues(alpha: 0.2)),
          boxShadow: [BoxShadow(color: kCyan.withValues(alpha: 0.1), blurRadius: 20)],
        ),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('GLOBAL RANK', style: TextStyle(color: kSubtle, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 200, end: rank > 0 ? rank.toDouble() : 999),
              duration: const Duration(milliseconds: 1400),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Text('#${v.toInt()}', style: const TextStyle(color: kText, fontSize: 44, fontWeight: FontWeight.w900, height: 1.0)),
            ),
            const SizedBox(height: 6),
            const Text('Active eco warriors', style: TextStyle(color: kMuted, fontSize: 13)),
          ])),
          const SizedBox(width: 16),
          Column(children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [kCyan.withValues(alpha: 0.3), kCyan.withValues(alpha: 0.1)]),
                border: Border.all(color: kCyan.withValues(alpha: 0.4), width: 2),
              ),
              child: const Center(child: Text('🏅', style: TextStyle(fontSize: 28))),
            ),
            const SizedBox(height: 8),
            Text(rank <= 10 && rank > 0 ? 'Top 1%' : rank <= 100 && rank > 0 ? 'Top 10%' : 'Ranked', style: const TextStyle(color: kCyan, fontWeight: FontWeight.bold, fontSize: 12)),
          ]),
        ]),
      ),
    );
  }

  Widget _impactStats() {
    final co2 = _profile?.totalCo2Kg ?? 0;
    final km = _profile?.totalGreenKm ?? 0;
    final trees = co2 / 21.0; // rough approx 21kg CO2 per tree per year

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeader(title: 'Total Impact'),
        const SizedBox(height: 14),
        Row(children: [
          StatChip(value: co2.toStringAsFixed(1), label: 'kg CO₂', icon: Icons.eco_rounded, color: kPrimary),
          const SizedBox(width: 10),
          StatChip(value: km.toStringAsFixed(1), label: 'Km Green', icon: Icons.directions_bike_rounded, color: kCyan),
          const SizedBox(width: 10),
          StatChip(value: trees.toStringAsFixed(1), label: 'Trees Eq', icon: Icons.park_rounded, color: kGold),
        ]),
      ]),
    );
  }

  Widget _achievementsGrid() {
    final allBadges = [
      {'key': 'first_step', 'emoji': '🌱', 'label': 'First Step',   'sub': 'Logged first walk',    'color': kPrimary},
      {'key': 'cyclist',    'emoji': '🚴', 'label': 'Cyclist',      'sub': 'First bike ride',      'color': kCyan},
      {'key': 'bill_buster','emoji': '⚡', 'label': 'Bill Buster',  'sub': 'First bill verified',  'color': kPurple},
      {'key': 'streak_7',   'emoji': '🔥', 'label': 'Streak King',  'sub': '7 day streak',         'color': kGold},
      {'key': 'top_100',    'emoji': '🏆', 'label': 'Top 100',      'sub': 'Global leaderboard',   'color': kGold},
      {'key': 'hero',       'emoji': '🌍', 'label': 'Planet Hero',  'sub': '20+ kg offset',        'color': kPrimary},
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
          itemCount: allBadges.length,
          itemBuilder: (_, i) {
            final b = allBadges[i];
            final badgeKey = b['key'] as String;
            final isUnlocked = _achievements.contains(badgeKey);
            final color = isUnlocked ? b['color'] as Color : kMuted.withValues(alpha: 0.3);
            
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 400 + i * 100),
              curve: Curves.easeOutBack,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                decoration: BoxDecoration(
                  color: isUnlocked ? kCard : kBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withValues(alpha: isUnlocked ? 0.2 : 0.1)),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(b['emoji'] as String, style: TextStyle(fontSize: 28, color: isUnlocked ? null : Colors.grey)),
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
