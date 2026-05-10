import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme.dart';
import 'auth_service.dart';

class AuthScreen extends StatefulWidget {
  final VoidCallback onAuthenticated;
  const AuthScreen({super.key, required this.onAuthenticated});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  bool _isLogin = true;
  bool _loading = false;
  final _emailCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _formKey      = GlobalKey<FormState>();

  late AnimationController _bgCtrl;
  late Animation<double> _bgAnim;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _bgAnim = CurvedAnimation(parent: _bgCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _usernameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      if (_isLogin) {
        final res = await AuthService.signIn(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
        );
        if (res.user != null && mounted) widget.onAuthenticated();
        else if (mounted) _showError('Invalid email or password');
      } else {
        final res = await AuthService.signUp(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
          username: _usernameCtrl.text.trim(),
        );
        if (res.user != null && mounted) {
          _showSuccess('Account created! Please check your email to verify.');
          setState(() => _isLogin = true);
        } else if (mounted) {
          _showError('Sign-up failed. Try a different email.');
        }
      }
    } on AuthException catch (e) {
      if (mounted) _showError(e.message);
    } catch (e) {
      if (mounted) _showError('Connection error — check your internet.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg), backgroundColor: const Color(0xFFEF4444), behavior: SnackBarBehavior.floating),
  );

  void _showSuccess(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg), backgroundColor: kPrimary, behavior: SnackBarBehavior.floating),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(children: [
        // Animated gradient background
        AnimatedBuilder(animation: _bgAnim, builder: (_, __) => Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.lerp(Alignment.topLeft, Alignment.bottomRight, _bgAnim.value)!,
              radius: 1.6,
              colors: [
                kPrimary.withValues(alpha: 0.08),
                kCyan.withValues(alpha: 0.04),
                kBg,
              ],
            ),
          ),
        )),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(children: [
              const SizedBox(height: 60),
              // Logo
              _logo(),
              const SizedBox(height: 48),
              // Card
              _formCard(),
              const SizedBox(height: 20),
              // Guest option
              TextButton(
                onPressed: widget.onAuthenticated,
                child: const Text('Continue as guest  →', style: TextStyle(color: kMuted, fontSize: 13)),
              ),
              const SizedBox(height: 40),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _logo() => Column(children: [
    Container(
      width: 72, height: 72,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [kPrimary, kCyan], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: kPrimary.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: const Center(child: Text('🌿', style: TextStyle(fontSize: 34))),
    ),
    const SizedBox(height: 20),
    const Text('EcoSphere', style: TextStyle(color: kText, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
    const SizedBox(height: 6),
    const Text('Track your impact. Save the planet.', style: TextStyle(color: kMuted, fontSize: 14)),
  ]);

  Widget _formCard() => AnimatedContainer(
    duration: const Duration(milliseconds: 350),
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: kCard,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: kBorder),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 30, offset: const Offset(0, 8))],
    ),
    child: Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Tab switcher
        Container(
          decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            _tab('Sign In',   isActive: _isLogin,  onTap: () => setState(() => _isLogin = true)),
            _tab('Register', isActive: !_isLogin, onTap: () => setState(() => _isLogin = false)),
          ]),
        ),
        const SizedBox(height: 24),
        // Username field (register only)
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: !_isLogin ? Column(key: const ValueKey('username'), children: [
            _field(controller: _usernameCtrl, label: 'Username', icon: Icons.person_rounded,
              validator: (v) => (v?.length ?? 0) < 2 ? 'At least 2 characters' : null),
            const SizedBox(height: 14),
          ]) : const SizedBox.shrink(key: ValueKey('nousername')),
        ),
        _field(controller: _emailCtrl, label: 'Email', icon: Icons.email_rounded,
          keyboardType: TextInputType.emailAddress,
          validator: (v) => (v?.contains('@') ?? false) ? null : 'Enter a valid email'),
        const SizedBox(height: 14),
        _field(controller: _passCtrl, label: 'Password', icon: Icons.lock_rounded,
          obscureText: true,
          validator: (v) => (v?.length ?? 0) >= 6 ? null : 'At least 6 characters'),
        const SizedBox(height: 24),
        SizedBox(height: 52, child: ElevatedButton(
          onPressed: _loading ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: _loading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Text(_isLogin ? 'Sign In' : 'Create Account', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        )),
      ]),
    ),
  );

  Widget _tab(String label, {required bool isActive, required VoidCallback onTap}) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? kPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label, textAlign: TextAlign.center,
          style: TextStyle(color: isActive ? Colors.white : kMuted, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    ),
  );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    obscureText: obscureText,
    keyboardType: keyboardType,
    validator: validator,
    style: const TextStyle(color: kText, fontSize: 14),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: kMuted, fontSize: 13),
      prefixIcon: Icon(icon, color: kSubtle, size: 18),
      filled: true,
      fillColor: kSurface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kPrimary, width: 1.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEF4444))),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFEF4444))),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
  );
}
