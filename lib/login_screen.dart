import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool   _isLoading       = false;
  bool   _obscurePassword = true;
  String _message         = '';
  bool   _isError         = false;

  late AnimationController _entryCtrl;
  late AnimationController _floatCtrl;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;
  late Animation<double>   _floatAnim;

  String get _baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8000';
      default:
        return 'http://127.0.0.1:8000';
    }
  }

  // ── Palette ──────────────────────────────────────────────
  static const _bg1    = Color(0xFFFFF3E8);  // warm cream
  static const _bg2    = Color(0xFFFFE0C8);  // soft peach
  static const _bg3    = Color(0xFFFFCDB2);  // deeper peach
  static const _terra  = Color(0xFFBF4E30);  // terracotta accent
  static const _sage   = Color(0xFF6B7F6E);  // sage green
  static const _ink    = Color(0xFF2D1B0E);  // warm almost-black
  static const _muted  = Color(0xFFAA8C7A);  // warm muted text
  static const _border = Color(0xFFE8D5C4);  // warm border
  static const _fill   = Color(0xFFFFFAF6);  // input fill

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);

    _fadeAnim  = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _floatAnim = Tween<double>(begin: -6.0, end: 6.0).animate(
        CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _floatCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final email    = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    if (email.isEmpty || password.isEmpty) {
      setState(() { _message = 'Please fill in both fields.'; _isError = true; });
      return;
    }
    setState(() { _isLoading = true; _message = ''; _isError = false; });
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200) {
        if (!mounted) return;
        Navigator.push(context, PageRouteBuilder(
          pageBuilder: (_, __, ___) =>
              OtpScreen2(email: email, baseUrl: _baseUrl),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(
            opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ));
        setState(() { _message = data['message'] ?? ''; _isError = false; });
      } else {
        setState(() { _message = data['detail'] ?? 'Login failed.'; _isError = true; });
      }
    } catch (_) {
      setState(() { _message = 'Cannot connect to server.'; _isError = true; });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_bg1, _bg2, _bg3],
          ),
        ),
        child: Stack(
          children: [
            // Decorative background blobs
            ..._buildDecoBlobs(),
            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          children: [
                            _buildFloatingIcon(),
                            const SizedBox(height: 28),
                            _buildCard(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Floating brand icon ────────────────────────────────
  Widget _buildFloatingIcon() {
    return AnimatedBuilder(
      animation: _floatAnim,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, _floatAnim.value),
        child: child,
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: _terra,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: _terra.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 16),
          const Text(
            'NEXUS',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _terra,
              letterSpacing: 4,
            ),
          ),
        ],
      ),
    );
  }

  // ── Main card ─────────────────────────────────────────
  Widget _buildCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: 0.08),
            blurRadius: 48,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(children: [
              Container(
                width: 4, height: 32,
                decoration: BoxDecoration(
                  color: _terra,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome back',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800,
                          color: _ink, letterSpacing: -0.5)),
                  Text('Sign in to your account',
                      style: TextStyle(fontSize: 13, color: _muted)),
                ],
              ),
            ]),
            const SizedBox(height: 32),

            // Fields
            _label('Email address'),
            const SizedBox(height: 8),
            _field(
              controller: _emailCtrl,
              hint: 'hello@example.com',
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 18),
            _label('Password'),
            const SizedBox(height: 8),
            _field(
              controller: _passwordCtrl,
              hint: '••••••••',
              icon: Icons.key_rounded,
              obscure: _obscurePassword,
              suffix: GestureDetector(
                onTap: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                child: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: _muted, size: 18,
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Button
            _ctaButton(),
            const SizedBox(height: 20),

            // Divider with text
            Row(children: [
              const Expanded(child: Divider(color: _border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('secure login',
                    style: TextStyle(
                        fontSize: 11, color: _muted.withValues(alpha: 0.7))),
              ),
              const Expanded(child: Divider(color: _border)),
            ]),

            if (_message.isNotEmpty) ...[
              const SizedBox(height: 16),
              _banner(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Text(t,
      style: const TextStyle(
          fontSize: 12, fontWeight: FontWeight.w700,
          color: _ink, letterSpacing: 0.3));

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffix,
  }) =>
      Container(
        decoration: BoxDecoration(
          color: _fill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border),
        ),
        child: TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, color: _ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: _muted.withValues(alpha: 0.6), fontSize: 14),
            prefixIcon: Icon(icon, color: _muted, size: 18),
            suffixIcon: suffix != null
                ? Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: suffix)
                : null,
            suffixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      );

  Widget _ctaButton() => SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton(
      onPressed: _isLoading ? null : _sendOtp,
      style: ElevatedButton.styleFrom(
        backgroundColor: _terra,
        foregroundColor: Colors.white,
        disabledBackgroundColor: _terra.withValues(alpha: 0.5),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: _isLoading
          ? const SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2))
          : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('Continue',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700,
                      letterSpacing: 0.2)),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 18),
            ]),
    ),
  );

  Widget _banner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: _isError
          ? const Color(0xFFFFF0EE)
          : const Color(0xFFF0FBF4),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
          color: _isError ? const Color(0xFFFFCBC4) : const Color(0xFFC6EDD6)),
    ),
    child: Row(
      children: [
        Icon(
          _isError
              ? Icons.warning_amber_rounded
              : Icons.check_circle_outline_rounded,
          size: 16,
          color: _isError ? _terra : _sage,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(_message,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _isError ? _terra : _sage)),
        ),
      ],
    ),
  );

  // ── Decorative background blobs ────────────────────────
  List<Widget> _buildDecoBlobs() {
    return [
      Positioned(
        top: -80, right: -80,
        child: _blob(220, const Color(0xFFFFB38E).withValues(alpha: 0.4)),
      ),
      Positioned(
        bottom: -60, left: -60,
        child: _blob(180, const Color(0xFFFF8C69).withValues(alpha: 0.25)),
      ),
      Positioned(
        top: MediaQuery.of(context).size.height * 0.4,
        right: -40,
        child: _blob(120, _sage.withValues(alpha: 0.12)),
      ),
      // Small geometric squares
      Positioned(
        top: 80, left: 30,
        child: _decoSquare(32, _terra.withValues(alpha: 0.12), 8),
      ),
      Positioned(
        bottom: 120, right: 40,
        child: _decoSquare(20, _sage.withValues(alpha: 0.15), 4),
      ),
    ];
  }

  Widget _blob(double size, Color color) => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );

  Widget _decoSquare(double size, Color color, double radius) => Transform.rotate(
    angle: math.pi / 6,
    child: Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}


