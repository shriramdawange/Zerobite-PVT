import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'home_dashboard_screen.dart';

/// ZeroBite Splash Screen with Premium Opening Animation
class SplashScreenAnimated extends StatefulWidget {
  const SplashScreenAnimated({super.key});

  @override
  State<SplashScreenAnimated> createState() => _SplashScreenAnimatedState();
}

class _SplashScreenAnimatedState extends State<SplashScreenAnimated>
    with TickerProviderStateMixin {
  late AnimationController _leafController;
  late AnimationController _morphController;
  late AnimationController _waveController;
  late AnimationController _peopleController;
  late AnimationController _textController;
  late AnimationController _transitionController;

  late Animation<double> _leafScale;
  late Animation<double> _morphProgress;
  late Animation<double> _waveRadius;
  late Animation<double> _peopleOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _logoSlide;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimationSequence();
  }

  void _setupAnimations() {
    // Step 2: Leaf grows
    _leafController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _leafScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _leafController, curve: Curves.elasticOut),
    );

    // Step 3: Leaf morphs into plate
    _morphController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _morphProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _morphController, curve: Curves.easeInOut),
    );

    // Step 4: Energy waves spread
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _waveRadius = Tween<double>(begin: 0.0, end: 200.0).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeOut),
    );

    // Step 5: People icons appear
    _peopleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _peopleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _peopleController, curve: Curves.easeIn),
    );

    // Step 6: Text fades in
    _textController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );

    // Step 7: Transition to home
    _transitionController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _logoSlide = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -2),
    ).animate(
      CurvedAnimation(parent: _transitionController, curve: Curves.easeInOut),
    );
  }

  Future<void> _startAnimationSequence() async {
    await Future.delayed(const Duration(milliseconds: 300));
    await _leafController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    await _morphController.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    await _waveController.forward();
    await _peopleController.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    await _textController.forward();
    await Future.delayed(const Duration(milliseconds: 800));
    await _transitionController.forward();
    
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeDashboardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  @override
  void dispose() {
    _leafController.dispose();
    _morphController.dispose();
    _waveController.dispose();
    _peopleController.dispose();
    _textController.dispose();
    _transitionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _leafController,
          _morphController,
          _waveController,
          _peopleController,
          _textController,
          _transitionController,
        ]),
        builder: (context, child) {
          return Stack(
            children: [
              // Center content
              Center(
                child: SlideTransition(
                  position: _logoSlide,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animated Icon (Leaf -> Plate)
                      SizedBox(
                        width: 200,
                        height: 200,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Energy waves (Step 4)
                            if (_waveRadius.value > 0)
                              ...List.generate(3, (index) {
                                final delay = index * 0.3;
                                final radius = _waveRadius.value * (1 - delay);
                                return Container(
                                  width: radius * 2,
                                  height: radius * 2,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFFFB8C00)
                                          .withValues(alpha: 0.3 - (delay * 0.1)),
                                      width: 2,
                                    ),
                                  ),
                                );
                              }),

                            // Main icon
                            ScaleTransition(
                              scale: _leafScale,
                              child: CustomPaint(
                                size: const Size(120, 120),
                                painter: _MorphingIconPainter(
                                  morphProgress: _morphProgress.value,
                                ),
                              ),
                            ),

                            // People icons (Step 5)
                            if (_peopleOpacity.value > 0)
                              ..._buildPeopleIcons(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Text (Step 6)
                      Opacity(
                        opacity: _textOpacity.value,
                        child: Column(
                          children: [
                            Text(
                              'ZeroBite',
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2E7D32),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Save Food. Feed People.',
                              style: TextStyle(
                                fontSize: 18,
                                color: const Color(0xFF37474F),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildPeopleIcons() {
    final positions = [
      const Offset(-80, -80),
      const Offset(80, -80),
      const Offset(-80, 80),
      const Offset(80, 80),
    ];

    return positions.map((offset) {
      return Positioned(
        left: 100 + offset.dx,
        top: 100 + offset.dy,
        child: Opacity(
          opacity: _peopleOpacity.value,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFB8C00).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              size: 20,
              color: Color(0xFFFB8C00),
            ),
          ),
        ),
      );
    }).toList();
  }
}

/// Custom painter for morphing leaf to plate animation
class _MorphingIconPainter extends CustomPainter {
  final double morphProgress;

  _MorphingIconPainter({required this.morphProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    if (morphProgress < 0.5) {
      // Draw leaf shape
      _drawLeaf(canvas, center, radius, paint);
    } else {
      // Draw plate/cloche shape
      _drawPlate(canvas, center, radius, paint);
    }
  }

  void _drawLeaf(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    path.moveTo(center.dx, center.dy - radius);
    
    // Leaf shape using bezier curves
    path.quadraticBezierTo(
      center.dx + radius * 0.8,
      center.dy - radius * 0.3,
      center.dx + radius * 0.5,
      center.dy + radius * 0.5,
    );
    path.quadraticBezierTo(
      center.dx,
      center.dy + radius,
      center.dx - radius * 0.5,
      center.dy + radius * 0.5,
    );
    path.quadraticBezierTo(
      center.dx - radius * 0.8,
      center.dy - radius * 0.3,
      center.dx,
      center.dy - radius,
    );

    canvas.drawPath(path, paint);

    // Leaf vein
    final veinPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    canvas.drawLine(
      Offset(center.dx, center.dy - radius * 0.8),
      Offset(center.dx, center.dy + radius * 0.8),
      veinPaint,
    );
  }

  void _drawPlate(Canvas canvas, Offset center, double radius, Paint paint) {
    // Draw plate base
    canvas.drawCircle(center, radius * 0.8, paint);

    // Draw cloche top
    final clochePaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final rect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - radius * 0.3),
      width: radius * 1.2,
      height: radius * 0.8,
    );
    canvas.drawArc(rect, math.pi, math.pi, false, clochePaint);

    // Draw handle
    canvas.drawCircle(
      Offset(center.dx, center.dy - radius * 0.7),
      radius * 0.1,
      paint,
    );
  }

  @override
  bool shouldRepaint(_MorphingIconPainter oldDelegate) {
    return oldDelegate.morphProgress != morphProgress;
  }
}
