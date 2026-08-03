import 'dart:math' as math;
import 'package:flutter/material.dart';

// ─── Particle Model ──────────────────────────────────────────────────────────
class ConfettiParticle {
  double x; // Percentage of width (0.0 to 1.0)
  double y; // Y coordinate in pixels
  double speed;
  double size;
  double rotation;
  double rotationSpeed;
  double swing;
  double swingSpeed;
  double swingRange;
  Color color;
  bool isLeaf;

  ConfettiParticle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.swing,
    required this.swingSpeed,
    required this.swingRange,
    required this.color,
    required this.isLeaf,
  });

  void update(double time) {
    y += speed;
    rotation += rotationSpeed;
    x += math.sin(time * swingSpeed + swing) * swingRange * 0.005;
    // Keep x within bounds
    if (x < 0.0) x = 0.0;
    if (x > 1.0) x = 1.0;
  }
}

// ─── Custom Painter for Confetti ─────────────────────────────────────────────
class ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;
  final double time;

  ConfettiPainter({required this.particles, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      paint.color = p.color;
      canvas.save();
      canvas.translate(p.x * size.width, p.y);
      canvas.rotate(p.rotation);

      if (p.isLeaf) {
        // Draw leaf shape
        final path = Path();
        path.moveTo(0, -p.size);
        path.quadraticBezierTo(p.size * 0.6, 0, 0, p.size);
        path.quadraticBezierTo(-p.size * 0.6, 0, 0, -p.size);
        canvas.drawPath(path, paint);
      } else {
        // Draw square confetti
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: p.size * 1.4, height: p.size * 0.8),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ConfettiPainter oldDelegate) => true;
}

// ─── Animated Dialog ─────────────────────────────────────────────────────────
class CheckoutSuccessDialog extends StatefulWidget {
  final double totalAmount;
  final double co2Saved;
  final VoidCallback onDismiss;

  const CheckoutSuccessDialog({
    super.key,
    required this.totalAmount,
    required this.co2Saved,
    required this.onDismiss,
  });

  @override
  State<CheckoutSuccessDialog> createState() => _CheckoutSuccessDialogState();
}

class _CheckoutSuccessDialogState extends State<CheckoutSuccessDialog> with TickerProviderStateMixin {
  late AnimationController _mainAnimController;
  late AnimationController _confettiController;

  // Staggered Animations
  late Animation<double> _badgeScale;
  late Animation<double> _checkmarkProgress;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _certificateOpacity;
  late Animation<Offset> _certificateSlide;
  late Animation<double> _buttonOpacity;

  final List<ConfettiParticle> _particles = [];
  final math.Random _random = math.Random();
  double _time = 0.0;

  @override
  void initState() {
    super.initState();

    // 1. Main entry animation controller (2 seconds)
    _mainAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    // 2. Confetti update animation controller
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(() {
        setState(() {
          _time += 0.05;
          for (final p in _particles) {
            p.update(_time);
            // Recycle particles that fall off the bottom of the dialog
            if (p.y > 550) {
              p.y = -20;
              p.x = _random.nextDouble();
              p.speed = 1.5 + _random.nextDouble() * 2.5;
            }
          }
        });
      });

    // 3. Set up staggered steps
    _badgeScale = CurvedAnimation(
      parent: _mainAnimController,
      curve: const Interval(0.0, 0.35, curve: Curves.elasticOut),
    );

    _checkmarkProgress = CurvedAnimation(
      parent: _mainAnimController,
      curve: const Interval(0.2, 0.55, curve: Curves.easeInOutBack),
    );

    _textOpacity = CurvedAnimation(
      parent: _mainAnimController,
      curve: const Interval(0.35, 0.65, curve: Curves.easeIn),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _mainAnimController,
      curve: const Interval(0.35, 0.65, curve: Curves.easeOutCubic),
    ));

    _certificateOpacity = CurvedAnimation(
      parent: _mainAnimController,
      curve: const Interval(0.5, 0.8, curve: Curves.easeIn),
    );

    _certificateSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _mainAnimController,
      curve: const Interval(0.5, 0.8, curve: Curves.easeOutCubic),
    ));

    _buttonOpacity = CurvedAnimation(
      parent: _mainAnimController,
      curve: const Interval(0.7, 1.0, curve: Curves.easeIn),
    );

    // 4. Initialize eco confetti particles
    final List<Color> ecoColors = [
      const Color(0xFF2E7D32), // Deep Green
      const Color(0xFF81C784), // Light Sage Green
      const Color(0xFFA5D6A7), // Soft Mint Green
      const Color(0xFFFFD54F), // Gold/Amber Accent
      const Color(0xFF4ADE80), // Vibrant Green
    ];

    for (int i = 0; i < 35; i++) {
      _particles.add(ConfettiParticle(
        x: _random.nextDouble(),
        y: -10.0 - _random.nextDouble() * 300,
        speed: 1.5 + _random.nextDouble() * 2.5,
        size: 6.0 + _random.nextDouble() * 8.0,
        rotation: _random.nextDouble() * math.pi * 2,
        rotationSpeed: (_random.nextDouble() - 0.5) * 0.15,
        swing: _random.nextDouble() * math.pi * 2,
        swingSpeed: 0.8 + _random.nextDouble() * 1.5,
        swingRange: 1.0 + _random.nextDouble() * 2.0,
        color: ecoColors[_random.nextInt(ecoColors.length)],
        isLeaf: _random.nextBool(), // 50% leaves, 50% square confetti
      ));
    }

    // Start both animations
    _mainAnimController.forward();
    _confettiController.repeat();
  }

  @override
  void dispose() {
    _mainAnimController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      elevation: 10,
      backgroundColor: isDark ? const Color(0xFF161616) : Colors.white,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // ── Background Confetti Painter ────────────────────────────────────
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: ConfettiPainter(particles: _particles, time: _time),
              ),
            ),
          ),

          // ── Main Content Container ─────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            width: double.infinity,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),

                  // ── Animated Eco Checkmark Badge ────────────────────────────────
                  ScaleTransition(
                    scale: _badgeScale,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.green.shade900.withOpacity(0.4) : Colors.green.shade50,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? Colors.green.shade600 : Colors.green.shade400,
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(isDark ? 0.3 : 0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: ScaleTransition(
                          scale: _checkmarkProgress,
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: isDark ? Colors.green.shade300 : Colors.green.shade700,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Animated Thank You Text ──────────────────────────────────────
                  FadeTransition(
                    opacity: _textOpacity,
                    child: SlideTransition(
                      position: _textSlide,
                      child: Column(
                        children: [
                          Text(
                            'Order Completed!',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Inter',
                              color: theme.textTheme.titleLarge?.color,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              'Thank you for shopping with us!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.green.shade300 : Colors.green.shade800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12.0),
                            child: Text(
                              'Your support for carbon-neutral fashion makes a real environmental difference.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: theme.hintColor,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Animated Offset Certificate ───────────────────────────────
                  FadeTransition(
                    opacity: _certificateOpacity,
                    child: SlideTransition(
                      position: _certificateSlide,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF4FBF7),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark ? Colors.green.shade900.withOpacity(0.5) : Colors.green.shade100,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.eco, color: Colors.green.shade600, size: 20),
                                const SizedBox(width: 8),
                                const Text(
                                  'Carbon Offset Certificate',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.green,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Divider(color: isDark ? Colors.grey.shade800 : Colors.green.shade100, height: 1),
                            const SizedBox(height: 12),
                            _buildCertificateRow(
                              context,
                              'Total Value',
                              '\$${widget.totalAmount.toStringAsFixed(2)}',
                            ),
                            const SizedBox(height: 8),
                            _buildCertificateRow(
                              context,
                              'Estimated CO2 Saved',
                              '${widget.co2Saved.toStringAsFixed(1)} kg CO2',
                              isGreen: true,
                            ),
                            const SizedBox(height: 8),
                            _buildCertificateRow(
                              context,
                              'Project Supported',
                              'VCS Rainforest Preservation',
                            ),
                            const SizedBox(height: 8),
                            _buildCertificateRow(
                              context,
                              'Certificate Status',
                              'Verified & Active',
                              isGreen: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Animated Catalog Button ────────────────────────────────────
                  FadeTransition(
                    opacity: _buttonOpacity,
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade800,
                          foregroundColor: Colors.white,
                          elevation: 1,
                          shadowColor: Colors.green.shade900.withOpacity(0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: widget.onDismiss,
                        child: const Text(
                          'Back to Catalog',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificateRow(BuildContext context, String label, String value, {bool isGreen = false}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: theme.hintColor.withOpacity(0.85),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isGreen
                  ? Colors.green.shade600
                  : (isDark ? Colors.grey.shade300 : Colors.black87),
            ),
          ),
        ),
      ],
    );
  }
}
