
import 'dart:math' as math;
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  final Widget destination;

  const SplashScreen({
    super.key,
    required this.destination,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _ringController;
  late final AnimationController _pulseController;
  late final AnimationController _particleController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineFade;

  static const Color darkPink = Color(0xFF982E72);
  static const Color rosePink = Color(0xFFC64D79);
  static const Color deepRose = Color(0xFF7B245F);

  static const int _particleCount = 16;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _logoScale = Tween<double>(
      begin: 0.35,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.58, curve: Curves.elasticOut),
      ),
    );

    _logoFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
    );

    _titleFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.30, 0.72, curve: Curves.easeOut),
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.65),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.30, 0.78, curve: Curves.easeOutCubic),
      ),
    );

    _taglineFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.60, 1.0, curve: Curves.easeIn),
    );

    _mainController.forward();

    // Keep the splash visible long enough for the animations to finish.
    Future.delayed(const Duration(milliseconds: 3400), () {
  if (!mounted) return;

  Navigator.of(context).pushReplacement(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 1200),
      reverseTransitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, animation, secondaryAnimation) {
        return widget.destination;
      },
      transitionsBuilder:
          (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOutCubicEmphasized,
        );

        return FadeTransition(
          opacity: curvedAnimation,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.96,
              end: 1.0,
            ).animate(curvedAnimation),
            child: child,
          ),
        );
      },
    ),
  );
});
  }

  @override
  void dispose() {
    _mainController.dispose();
    _ringController.dispose();
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                deepRose,
                darkPink,
                rosePink,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // Soft background glow.
              Positioned(
                top: -100,
                right: -90,
                child: _glowCircle(300, 0.09),
              ),
              Positioned(
                bottom: -130,
                left: -90,
                child: _glowCircle(330, 0.08),
              ),
              Positioned(
                top: MediaQuery.sizeOf(context).height * 0.28,
                left: -65,
                child: _glowCircle(140, 0.055),
              ),

              // Slowly floating background particles.
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _particleController,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: _ParticlePainter(
                          progress: _particleController.value,
                          count: _particleCount,
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Decorative rotating orbital rings around the logo.
              Center(
                child: AnimatedBuilder(
                  animation: _ringController,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _ringController.value * 2 * math.pi,
                      child: SizedBox(
                        width: 190,
                        height: 190,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.19),
                                  width: 1.1,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.topCenter,
                              child: _orbitDot(9),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: _orbitDot(6),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Main animated brand content.
              Center(
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _mainController,
                    _pulseController,
                  ]),
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _logoFade,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Glowing glass logo.
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final pulse =
                              1.0 + (_pulseController.value * 0.045);

                          return Transform.scale(
                            scale: pulse,
                            child: Container(
                              width: 124,
                              height: 124,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(38),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.23),
                                    Colors.white.withValues(alpha: 0.07),
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: rosePink.withValues(
                                      alpha: 0.32 +
                                          (_pulseController.value * 0.12),
                                    ),
                                    blurRadius: 35,
                                    spreadRadius: 3,
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.12),
                                    blurRadius: 25,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned(
                                    top: 10,
                                    left: 15,
                                    child: Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white.withValues(
                                          alpha: 0.10,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.sign_language_rounded,
                                    color: Colors.white,
                                    size: 70,
                                  ),
                                  Positioned(
                                    bottom: 15,
                                    right: 15,
                                    child: Container(
                                      width: 9,
                                      height: 9,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 34),

                      // Animated app name.
                      FadeTransition(
                        opacity: _titleFade,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: const Text(
                            'DeafConnect',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 35,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.9,
                              height: 1.15,
                              shadows: [
                                Shadow(
                                  color: Color(0x337B245F),
                                  blurRadius: 18,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Animated underline.
                      FadeTransition(
                        opacity: _titleFade,
                        child: Container(
                          width: 54,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.35),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Tagline appears after the title.
                      FadeTransition(
                        opacity: _taglineFade,
                        child: Column(
                          children: [
                            Text(
                              'COMMUNICATION WITHOUT BARRIERS',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.95),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.0,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Let your hands speak for you.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.82),
                                fontSize: 14,
                                letterSpacing: 0.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Loading indicator and animated progress line.
              Positioned(
                left: 32,
                right: 32,
                bottom: 44,
                child: FadeTransition(
                  opacity: _taglineFade,
                  child: Column(
                    children: [
                      Text(
                        'MAKING COMMUNICATION EASIER',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        height: 3,
                        width: 115,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: AnimatedBuilder(
                          animation: _particleController,
                          builder: (context, child) {
                            return Align(
                              alignment: Alignment(
                                -1.0 + (_particleController.value * 2),
                                0,
                              ),
                              child: Container(
                                width: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withValues(
                                        alpha: 0.5,
                                      ),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glowCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity),
          width: 1.2,
        ),
      ),
    );
  }

  Widget _orbitDot(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.45),
            blurRadius: 10,
          ),
        ],
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  final int count;

  const _ParticlePainter({
    required this.progress,
    required this.count,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < count; i++) {
      final seed = i * 37.0;

      final x = ((seed * 13.7) % 100) / 100 * size.width;
      final baseY = ((seed * 7.3) % 100) / 100 * size.height;
      final drift = (progress * 70 + seed * 1.7) % (size.height + 30);
      final y = (baseY - drift + size.height + 30) % size.height;
      final radius = 1.2 + ((i % 3) * 0.7);
      final opacity =
          0.12 + (0.18 * (0.5 + 0.5 * math.sin(progress * 2 * math.pi + i)));

      paint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.count != count;
  }
}
