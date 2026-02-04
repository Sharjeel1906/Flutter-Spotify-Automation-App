import 'dart:math';
import 'package:flutter/material.dart';
import 'package:playlist_maker/view/decide_screen.dart';

void main() => runApp(const BillspotSplashApp());

class BillspotSplashApp extends StatelessWidget {
  const BillspotSplashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final int particleCount = 50;
  final Random random = Random();
  late List<Particle> particles;

  @override
  void initState() {
    super.initState();

    particles = List.generate(
      particleCount,
          (index) => Particle(random),
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    // Navigate after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DecideScreen()),
      );
    });
  }


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Gradient for background
  LinearGradient get backgroundGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1DB954), Colors.black],
  );

  @override
  Widget build(BuildContext context) {
    final double logoSize = 120;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: backgroundGradient,
            ),
          ),

          // Optional faint geometric patterns / gloss
          CustomPaint(
            painter: BackgroundPatternPainter(),
          ),

          // Floating particles
          ...particles.map((p) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final double offsetY =
                    sin(_controller.value * 2 * pi + p.phase) * p.range;
                return Positioned(
                  left: p.x * MediaQuery.of(context).size.width,
                  top: p.y * MediaQuery.of(context).size.height + offsetY,
                  child: Opacity(
                    opacity: p.opacity,
                    child: Container(
                      width: p.size,
                      height: p.size,
                      decoration: BoxDecoration(
                        color: Colors.greenAccent.withOpacity(0.6),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.greenAccent.withOpacity(0.5),
                            blurRadius: 6,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }).toList(),

          // Centered logo with glow
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                double glow = 4 + 6 * _controller.value;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo
                    Container(
                      width: logoSize,
                      height: logoSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1DB954), Colors.greenAccent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.greenAccent.withOpacity(0.6),
                            blurRadius: glow,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.music_note,
                          size: 60,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // App Name
                    Text(
                      'BillSpot',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.greenAccent.withOpacity(0.6),
                            blurRadius: 12 * _controller.value + 2,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Particle model
class Particle {
  double x;
  double y;
  double size;
  double opacity;
  double range;
  double phase;

  Particle(Random random)
      : x = random.nextDouble(),
        y = random.nextDouble(),
        size = random.nextDouble() * 6 + 2,
        opacity = random.nextDouble() * 0.8 + 0.2,
        range = random.nextDouble() * 20 + 10,
        phase = random.nextDouble() * 2 * pi;
}

// Optional subtle geometric patterns painter
class BackgroundPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;

    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i - 40, size.height), paint);
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
