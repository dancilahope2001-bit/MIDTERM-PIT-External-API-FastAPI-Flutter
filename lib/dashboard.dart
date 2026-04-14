import 'dart:math' as math;
import 'package:flutter/material.dart';

class Dashboard2 extends StatefulWidget {
  final String email;
  const Dashboard2({super.key, required this.email});

  @override
  State<Dashboard2> createState() => _Dashboard2State();
}

class _Dashboard2State extends State<Dashboard2>
    with TickerProviderStateMixin {
  late AnimationController _entryCtrl;
  late AnimationController _checkCtrl;
  late Animation<double>   _fadeAnim;
  late Animation<double>   _checkAnim;
  late Animation<double>   _scaleCardAnim;

  // ── Palette ──────────────────────────────────────────────
  static const _bg1    = Color(0xFFFFF3E8);
  static const _bg2    = Color(0xFFFFE0C8);
  static const _bg3    = Color(0xFFFFCDB2);
  static const _terra  = Color(0xFFBF4E30);
  static const _terraL = Color(0xFFFFF0EE);
  static const _sage   = Color(0xFF6B7F6E);
  static const _sageL  = Color(0xFFEDF3EE);
  static const _gold   = Color(0xFFD4A853);
  static const _goldL  = Color(0xFFFFF8EC);
  static const _ink    = Color(0xFF2D1B0E);
  static const _muted  = Color(0xFFAA8C7A);
  static const _border = Color(0xFFE8D5C4);

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _checkCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));

    _fadeAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _checkAnim = CurvedAnimation(
        parent: _checkCtrl, curve: Curves.elasticOut);
    _scaleCardAnim = Tween<double>(begin: 0.92, end: 1.0).animate(
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));

    _entryCtrl.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _checkCtrl.forward();
    });
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _checkCtrl.dispose();
    super.dispose();
  }

  String get _displayName {
    final local = widget.email.split('@').first;
    return local[0].toUpperCase() + local.substring(1);
  }

  String get _initials {
    final parts = widget.email.split('@').first.split('.');
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return widget.email[0].toUpperCase();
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
            ..._blobs(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: ScaleTransition(
                      scale: _scaleCardAnim,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          children: [
                            _buildSuccessBadge(),
                            const SizedBox(height: 24),
                            _buildMainCard(),
                            const SizedBox(height: 16),
                            _buildStatsRow(),
                            const SizedBox(height: 16),
                            _buildActionRow(),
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

  // ── Animated success check ───────────────────────────────
  Widget _buildSuccessBadge() {
    return AnimatedBuilder(
      animation: _checkAnim,
      builder: (_, __) => Transform.scale(
        scale: _checkAnim.value,
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer ring
                Container(
                  width: 90, height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _terra.withValues(alpha: 0.1),
                  ),
                ),
                // Inner circle
                Container(
                  width: 68, height: 68,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: _terra,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'NEXUS',
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: _terra, letterSpacing: 4),
            ),
          ],
        ),
      ),
    );
  }

  // ── Main welcome card ────────────────────────────────────
  Widget _buildMainCard() {
    return Container(
      width: double.infinity,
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
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            // Avatar
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: _terra,
                shape: BoxShape.circle,
                border: Border.all(
                    color: const Color(0xFFFFE0D8), width: 4),
              ),
              child: Center(
                child: Text(_initials,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),

            // Greeting
            Text(
              'Welcome back,',
              style: TextStyle(
                  fontSize: 13,
                  color: _muted.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              _displayName,
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w800,
                  color: _ink, letterSpacing: -0.5),
            ),
            const SizedBox(height: 4),
            Text(widget.email,
                style: const TextStyle(
                    fontSize: 12, color: _muted)),
            const SizedBox(height: 20),

            // Verified pill
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FBF4),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFC6EDD6)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded,
                      size: 14, color: _sage),
                  SizedBox(width: 6),
                  Text('Identity Verified',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700,
                          color: _sage)),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Divider
            const Divider(color: Color(0xFFF0E8E0)),
            const SizedBox(height: 20),

            // Sign out
            SizedBox(
              width: double.infinity, height: 48,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context, '/', (r) => false),
                icon: const Icon(Icons.logout_rounded,
                    size: 16, color: _muted),
                label: const Text('Sign Out',
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600,
                        color: _muted)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _border),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Stats row cards ──────────────────────────────────────
  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(child: _statCard(
            icon: Icons.shield_rounded,
            iconColor: _terra,
            bgColor: _terraL,
            label: 'Security',
            value: 'High')),
        const SizedBox(width: 12),
        Expanded(child: _statCard(
            icon: Icons.bolt_rounded,
            iconColor: _gold,
            bgColor: _goldL,
            label: 'Session',
            value: 'Active')),
        const SizedBox(width: 12),
        Expanded(child: _statCard(
            icon: Icons.email_rounded,
            iconColor: _sage,
            bgColor: _sageL,
            label: 'Auth',
            value: 'OTP')),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    required String value,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: _ink.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                  color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(height: 10),
            Text(value,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800,
                    color: _ink)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(fontSize: 10, color: _muted)),
          ],
        ),
      );

  // ── Action buttons row ───────────────────────────────────
  Widget _buildActionRow() {
    return Row(
      children: [
        Expanded(
          child: _actionBtn(
            icon: Icons.person_outline_rounded,
            label: 'Profile',
            color: _terra,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionBtn(
            icon: Icons.settings_outlined,
            label: 'Settings',
            color: _sage,
          ),
        ),
      ],
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required Color color,
  }) =>
      Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _ink.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700,
                    color: color)),
          ],
        ),
      );

  // ── Background decoration ────────────────────────────────
  List<Widget> _blobs() => [
    Positioned(top: -80, right: -80,
        child: _blob(220,
            const Color(0xFFFFB38E).withValues(alpha: 0.4))),
    Positioned(bottom: -60, left: -60,
        child: _blob(180,
            const Color(0xFFFF8C69).withValues(alpha: 0.25))),
    Positioned(top: 80, left: 30,
        child: _decoSquare(32, _terra.withValues(alpha: 0.1), 8)),
    Positioned(bottom: 100, right: 40,
        child: _decoSquare(20, _sage.withValues(alpha: 0.12), 4)),
  ];

  Widget _blob(double size, Color color) => Container(
      width: size, height: size,
      decoration:
          BoxDecoration(shape: BoxShape.circle, color: color));

  Widget _decoSquare(double size, Color color, double r) =>
      Transform.rotate(
        angle: math.pi / 6,
        child: Container(
            width: size, height: size,
            decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(r))),
      );
}