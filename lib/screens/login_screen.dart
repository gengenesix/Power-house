import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/account_picker.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _rightFade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _fadeAnim = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(-0.06, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    ));
    _rightFade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _showAccountPicker() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => const AccountPickerDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _GridPainter()),
          ),
          w > 860
              ? Row(children: [
                  Expanded(flex: 55, child: _brandPanel()),
                  Expanded(flex: 45, child: _loginPanel()),
                ])
              : SingleChildScrollView(
                  child: Column(children: [_brandPanel(), _loginPanel()]),
                ),
        ],
      ),
    );
  }

  Widget _brandPanel() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Container(
          constraints: const BoxConstraints(minHeight: 600),
          padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 72),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _logoMark(),
              const SizedBox(height: 40),
              Text(
                'POWER',
                style: GoogleFonts.barlowCondensed(
                  color: const Color(0xFFE6EDF3),
                  fontSize: 104,
                  fontWeight: FontWeight.w900,
                  height: 0.88,
                  letterSpacing: -3,
                ),
              ),
              RichText(
                text: TextSpan(children: [
                  TextSpan(
                    text: 'HO',
                    style: GoogleFonts.barlowCondensed(
                      color: const Color(0xFFE6EDF3),
                      fontSize: 104,
                      fontWeight: FontWeight.w900,
                      height: 0.88,
                      letterSpacing: -3,
                    ),
                  ),
                  TextSpan(
                    text: 'USE',
                    style: GoogleFonts.barlowCondensed(
                      color: const Color(0xFFF59E0B),
                      fontSize: 104,
                      fontWeight: FontWeight.w900,
                      height: 0.88,
                      letterSpacing: -3,
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 24),
              Container(width: 72, height: 3, color: const Color(0xFFF59E0B)),
              const SizedBox(height: 18),
              Text(
                'WAREHOUSE MANAGEMENT SYSTEM',
                style: GoogleFonts.spaceGrotesk(
                  color: const Color(0xFF8B949E),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 3.5,
                ),
              ),
              const SizedBox(height: 52),
              ...[
                (Icons.inventory_2_outlined, 'Real-time inventory tracking'),
                (Icons.local_shipping_outlined, 'Order & shipment management'),
                (Icons.bar_chart_outlined, 'Analytics & reporting'),
              ].map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _bullet(e.$1, e.$2),
                  )),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF30363D)),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.circle,
                      color: Color(0xFF3FB950),
                      size: 8,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'All systems operational',
                      style: GoogleFonts.spaceGrotesk(
                        color: const Color(0xFF8B949E),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logoMark() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          'PH',
          style: GoogleFonts.barlowCondensed(
            color: const Color(0xFF0D1117),
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _bullet(IconData icon, String label) {
    return Row(children: [
      Icon(icon, color: const Color(0xFFF59E0B), size: 16),
      const SizedBox(width: 12),
      Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          color: const Color(0xFF8B949E),
          fontSize: 14,
        ),
      ),
    ]);
  }

  Widget _loginPanel() {
    return FadeTransition(
      opacity: _rightFade,
      child: Container(
        constraints: const BoxConstraints(minHeight: 600),
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: Color(0xFF21262D), width: 1)),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back',
                    style: GoogleFonts.barlowCondensed(
                      color: const Color(0xFFE6EDF3),
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in to access your warehouse dashboard',
                    style: GoogleFonts.spaceGrotesk(
                      color: const Color(0xFF8B949E),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 36),
                  _googleButton(),
                  const SizedBox(height: 32),
                  Row(children: [
                    const Expanded(
                        child: Divider(color: Color(0xFF30363D), height: 1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        'SECURE ACCESS',
                        style: GoogleFonts.spaceGrotesk(
                          color: const Color(0xFF484F58),
                          fontSize: 10,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                    const Expanded(
                        child: Divider(color: Color(0xFF30363D), height: 1)),
                  ]),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _badge(Icons.lock_outline, 'SSL'),
                      _badge(Icons.verified_user_outlined, 'SSO'),
                      _badge(Icons.cloud_outlined, 'Cloud'),
                      _badge(Icons.shield_outlined, 'Encrypted'),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Center(
                    child: Text(
                      'v1.0.0  ·  Abels Power-House WMS',
                      style: GoogleFonts.spaceGrotesk(
                        color: const Color(0xFF484F58),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _googleButton() {
    return _HoverButton(
      onTap: _showAccountPicker,
      child: Container(
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _GoogleGIcon(size: 20),
            const SizedBox(width: 10),
            Text(
              'Sign in with Google',
              style: GoogleFonts.roboto(
                color: const Color(0xFF3C4043),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(IconData icon, String label) {
    return Column(children: [
      Icon(icon, color: const Color(0xFF484F58), size: 17),
      const SizedBox(height: 4),
      Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          color: const Color(0xFF484F58),
          fontSize: 10,
        ),
      ),
    ]);
  }
}

// ── Hover button wrapper ──────────────────────────────────────────────────────

class _HoverButton extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;

  const _HoverButton({required this.onTap, required this.child});

  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: _hovered ? 0.88 : 1.0,
          child: widget.child,
        ),
      ),
    );
  }
}

// ── Google G icon ─────────────────────────────────────────────────────────────

class _GoogleGIcon extends StatelessWidget {
  final double size;
  const _GoogleGIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GoogleGPainter(),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = size.width * 0.18..strokeCap = StrokeCap.butt;

    // Blue arc (top-right going around to bottom-right)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.82),
      -math.pi * 0.22,
      -math.pi * 1.55,
      false,
      paint,
    );

    // Red arc (bottom-right)
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.82),
      math.pi * 0.22,
      math.pi * 0.28,
      false,
      paint,
    );

    // Yellow arc (bottom)
    paint.color = const Color(0xFFFBBC04);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.82),
      math.pi * 0.5,
      math.pi * 0.5,
      false,
      paint,
    );

    // Green arc (top-left)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.82),
      math.pi,
      math.pi * 0.22,
      false,
      paint,
    );

    // Horizontal bar of the G
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.18
      ..color = const Color(0xFF4285F4);
    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + r * 0.82, cy),
      paint,
    );
  }

  @override
  bool shouldRepaint(_GoogleGPainter old) => false;
}

// ── Background grid painter ───────────────────────────────────────────────────

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF21262D).withValues(alpha: 0.5)
      ..strokeWidth = 0.5;
    const step = 44.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}
