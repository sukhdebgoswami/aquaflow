import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'auth/login_screen.dart';
import 'home/home_shell.dart';

/// Splash screen shown for a moment every time the app starts, before we
/// know whether the customer is already logged in. Mirrors the fish-swim
/// loading animation used on the web login page (index.php) so the brand
/// feels consistent across web and app.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  // Slow up/down + tilt bob, like the web version's `fishSwim` keyframes.
  late final AnimationController _swimController;
  // Fast little tail-flick, like the web version's `tailWag` keyframes.
  late final AnimationController _tailController;
  // Drives the loading bar filling up.
  late final AnimationController _barController;

  @override
  void initState() {
    super.initState();

    _swimController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2500))..repeat();
    _tailController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400))..repeat(reverse: true);
    _barController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();

    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    final auth = context.read<AuthProvider>();

    // Run the real session check and a minimum splash duration in parallel,
    // so the animation always gets a moment to play (even on a fast local
    // network) but never blocks longer than the actual auth check needs.
    await Future.wait([
      auth.tryRestoreSession(),
      Future.delayed(const Duration(milliseconds: 2400)),
    ]);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => auth.status == AuthStatus.loggedIn ? const HomeShell() : const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _swimController.dispose();
    _tailController.dispose();
    _barController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // slate-900, same as the web splash
      body: Stack(
        children: [
          // Soft glow blobs in the corners, like the web version's blurred backdrop.
          Positioned(
            top: -120,
            left: -100,
            child: _GlowBlob(color: const Color(0xFF2563EB).withOpacity(0.18)),
          ),
          Positioned(
            bottom: -120,
            right: -100,
            child: _GlowBlob(color: const Color(0xFF06B6D4).withOpacity(0.18)),
          ),

          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 180,
                  height: 130,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_swimController, _tailController]),
                    builder: (context, _) {
                      final t = _swimController.value * 2 * math.pi;
                      final bob = math.sin(t) * 8; // vertical bob
                      final tilt = math.sin(t) * 0.07; // gentle rotation

                      return Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          // Rising bubbles behind the fish.
                          ..._buildBubbles(),
                          Transform.translate(
                            offset: Offset(0, bob),
                            child: Transform.rotate(
                              angle: tilt,
                              child: CustomPaint(
                                size: const Size(160, 96),
                                painter: _FishPainter(tailWag: _tailController.value),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/logo.png',
                        width: 34,
                        height: 34,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'AQUA FLOW',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'CUSTOMER APP',
                  style: TextStyle(
                    color: Color(0xFF94A3B8), // slate-400
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 24),
                // Loading bar, filling once like the web splash.
                SizedBox(
                  width: 200,
                  height: 6,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      color: const Color(0xFF1E293B), // slate-800
                      child: AnimatedBuilder(
                        animation: _barController,
                        builder: (context, _) {
                          return FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: Curves.easeOut.transform(_barController.value),
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF3B82F6), Color(0xFF22D3EE), Color(0xFF2DD4BF)],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: Text(
              'AquaFlow Customer App',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.35),
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBubbles() {
    // Three bubbles rising at staggered speeds/delays, looping with the
    // swim controller so no extra AnimationControllers are needed.
    final specs = [
      (dx: 46.0, size: 7.0, color: const Color(0xFF22D3EE), delay: 0.0),
      (dx: 60.0, size: 9.0, color: const Color(0xFF93C5FD), delay: 0.35),
      (dx: 38.0, size: 5.0, color: const Color(0xFF5EEAD4), delay: 0.6),
    ];

    return specs.map((b) {
      final phase = (_swimController.value + b.delay) % 1.0;
      final dy = 30 - (phase * 90); // rise upward
      final opacity = phase < 0.15 ? phase / 0.15 : (phase > 0.75 ? (1 - phase) / 0.25 : 1.0);
      return Positioned(
        right: b.dx,
        top: 40 + dy,
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Container(
            width: b.size,
            height: b.size,
            decoration: BoxDecoration(color: b.color, shape: BoxShape.circle),
          ),
        ),
      );
    }).toList();
  }
}

class _GlowBlob extends StatelessWidget {
  final Color color;
  const _GlowBlob({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 320,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
      ),
    );
  }
}

/// Paints a simple glowing fish shape, echoing the SVG fish used on the
/// web splash: a streamlined body, a wagging tail, an eye, and two fins.
class _FishPainter extends CustomPainter {
  final double tailWag; // 0..1, ping-pongs
  _FishPainter({required this.tailWag});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0369A1), Color(0xFF0284C7), Color(0xFF22D3EE)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Glow behind the body.
    canvas.drawCircle(
      Offset(w * 0.55, h * 0.5),
      w * 0.32,
      Paint()
        ..color = const Color(0xFF22D3EE).withOpacity(0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    // Body (a rounded lens/almond shape).
    final body = Path()
      ..moveTo(w * 0.14, h * 0.5)
      ..cubicTo(w * 0.30, h * 0.14, w * 0.72, h * 0.10, w * 0.92, h * 0.5)
      ..cubicTo(w * 0.72, h * 0.90, w * 0.30, h * 0.86, w * 0.14, h * 0.5)
      ..close();
    canvas.drawPath(body, bodyPaint);

    // Tail (wags left/right around a hinge at the body's tail end).
    final wag = (tailWag - 0.5) * 0.5; // radians, small swing
    canvas.save();
    canvas.translate(w * 0.14, h * 0.5);
    canvas.rotate(wag);
    final tail = Path()
      ..moveTo(0, 0)
      ..lineTo(-w * 0.14, -h * 0.28)
      ..cubicTo(-w * 0.18, -h * 0.05, -w * 0.16, h * 0.05, -w * 0.18, h * 0.02)
      ..lineTo(-w * 0.14, h * 0.30)
      ..close();
    canvas.drawPath(
      tail,
      Paint()
        ..shader = const LinearGradient(colors: [Color(0xFF22D3EE), Color(0xFF0369A1)])
            .createShader(Rect.fromLTWH(-w * 0.2, -h * 0.3, w * 0.2, h * 0.6)),
    );
    canvas.restore();

    // Dorsal + ventral fins.
    final finPaint = Paint()..color = const Color(0xFF0284C7).withOpacity(0.85);
    final dorsal = Path()
      ..moveTo(w * 0.42, h * 0.16)
      ..quadraticBezierTo(w * 0.55, -h * 0.05, w * 0.66, h * 0.14)
      ..lineTo(w * 0.42, h * 0.16)
      ..close();
    canvas.drawPath(dorsal, finPaint);
    final ventral = Path()
      ..moveTo(w * 0.40, h * 0.86)
      ..quadraticBezierTo(w * 0.52, h * 1.04, w * 0.62, h * 0.84)
      ..lineTo(w * 0.40, h * 0.86)
      ..close();
    canvas.drawPath(ventral, finPaint);

    // Eye.
    canvas.drawCircle(Offset(w * 0.78, h * 0.42), 6, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(w * 0.785, h * 0.415), 2.6, Paint()..color = const Color(0xFF0F172A));
  }

  @override
  bool shouldRepaint(covariant _FishPainter oldDelegate) => oldDelegate.tailWag != tailWag;
}