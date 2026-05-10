import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme.dart';
import 'dashboard_screen.dart';
import 'gps_screen.dart';
import 'bill_screen.dart';
import 'profile_screen.dart';
import 'auth_screen.dart';
import 'auth_service.dart';
import 'background_service.dart';
import 'session_store.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init Supabase
  await Supabase.initialize(
    url: kSupabaseUrl,
    anonKey: kSupabaseAnon,
  );

  // Load local session history
  await SessionStore().load();

  // Init background tracking service
  await initializeService();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: kSurface,
  ));
  runApp(const EcoSphereApp());
}

class EcoSphereApp extends StatelessWidget {
  const EcoSphereApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoSphere',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const _AppEntry(),
    );
  }
}

// ─── Auth gate ─────────────────────────────────────────────────
class _AppEntry extends StatefulWidget {
  const _AppEntry();
  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  // If already signed in from a previous session, skip auth screen
  bool _authed = AuthService.isSignedIn;

  @override
  Widget build(BuildContext context) {
    if (!_authed) {
      return AuthScreen(onAuthenticated: () => setState(() => _authed = true));
    }
    return const MainNavigation();
  }
}

// ─── Navigation ───────────────────────────────────────────────
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  static const _screens = [
    DashboardScreen(),
    GpsScreen(),
    BillScreen(),
    ProfileScreen(),
  ];

  static const _items = [
    _NavDef(icon: Icons.eco_rounded,              label: 'Impact', color: kPrimary),
    _NavDef(icon: Icons.radio_button_checked,     label: 'Track',  color: kCyan),
    _NavDef(icon: Icons.receipt_long_rounded,     label: 'Bills',  color: kPurple),
    _NavDef(icon: Icons.person_rounded,           label: 'Me',     color: kGold),
  ];

  void _onTap(int i) {
    HapticFeedback.lightImpact();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
                .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(_index), child: _screens[_index]),
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _index,
        items: _items,
        onTap: _onTap,
      ),
    );
  }
}

// ─── Custom Bottom Nav ────────────────────────────────────────
class _NavDef {
  final IconData icon;
  final String label;
  final Color color;
  const _NavDef({required this.icon, required this.label, required this.color});
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final List<_NavDef> items;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.currentIndex, required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06))),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 24, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: List.generate(items.length, (i) {
              final def = items[i];
              final active = currentIndex == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: active ? def.color.withOpacity(0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        child: Icon(def.icon, color: active ? def.color : kMuted, size: active ? 26 : 22),
                      ),
                      const SizedBox(height: 3),
                      Text(def.label,
                        style: TextStyle(fontSize: 10, fontWeight: active ? FontWeight.bold : FontWeight.normal, color: active ? def.color : kMuted),
                      ),
                    ]),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
