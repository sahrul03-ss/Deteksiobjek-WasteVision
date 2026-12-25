import 'package:flutter/material.dart';
import '../services/yolo_service.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2800));
  late final Animation<double> _shapes = CurvedAnimation(
      parent: _c, curve: const Interval(0.0, 0.45, curve: Curves.elasticOut));
  late final Animation<double> _logo = CurvedAnimation(
      parent: _c, curve: const Interval(0.15, 0.55, curve: Curves.easeOutBack));
  late final Animation<double> _text = CurvedAnimation(
      parent: _c, curve: const Interval(0.40, 0.70, curve: Curves.easeOutCubic));
  late final Animation<double> _bar = CurvedAnimation(
      parent: _c, curve: const Interval(0.45, 1.0, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final anim = _c.forward();
    // beri animasi awal jalan dulu sebelum memuat model (berat)
    await Future.delayed(const Duration(milliseconds: 900));
    try {
      await YoloService.instance.load();
    } catch (e) {
      debugPrint('MODEL GAGAL: $e');
    }
    await anim;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, __, ___) => const MainNavigation(),
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _logoImage() => ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Image.asset(
          'assets/images/logo.png',
          width: 120,
          height: 120,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Container(
            width: 120,
            height: 120,
            color: AppColors.orange,
            child: const Icon(Icons.recycling,
                size: 64, color: AppColors.cream),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final s = _shapes.value;
          final l = _logo.value;
          final t = _text.value.clamp(0.0, 1.0);
          return Stack(
            children: [
              Positioned(
                top: -70,
                right: -60,
                child: Transform.scale(
                    scale: s, child: _dot(220, AppColors.yellow)),
              ),
              Positioned(
                bottom: -90,
                left: -50,
                child: Transform.scale(
                    scale: s, child: _dot(240, AppColors.orange)),
              ),
              Positioned(
                top: mq.size.height * 0.18,
                left: 28,
                child: Transform.rotate(
                  angle: 0.35 * s,
                  child: Transform.scale(
                    scale: s,
                    child: Container(width: 46, height: 46, color: AppColors.blue),
                  ),
                ),
              ),
              Positioned(
                bottom: mq.size.height * 0.24,
                right: 36,
                child: Transform.scale(
                  scale: s,
                  child: CustomPaint(
                    size: const Size(44, 40),
                    painter: _TrianglePainter(AppColors.ink),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: l.clamp(0.0, 1.0),
                      child: Transform.scale(
                          scale: 0.6 + 0.4 * l, child: _logoImage()),
                    ),
                    const SizedBox(height: 28),
                    Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - t)),
                        child: Column(
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text.rich(TextSpan(
                                style: AppTheme.display(32),
                                children: const [
                                  TextSpan(
                                      text: 'WASTE',
                                      style: TextStyle(color: AppColors.ink)),
                                  TextSpan(
                                      text: 'VISION',
                                      style: TextStyle(color: AppColors.blue)),
                                  TextSpan(
                                      text: ' AI',
                                      style:
                                          TextStyle(color: AppColors.orange)),
                                ],
                              )),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'DETEKSI & KLASIFIKASI SAMPAH',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.6,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 32,
                right: 32,
                bottom: 56 + mq.padding.bottom,
                child: Opacity(
                  opacity: t,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('MEMUAT MODEL AI',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2)),
                          Text('${(_bar.value * 100).round()}%',
                              style: const TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 14,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.ink, width: 2.5),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: _bar.value.clamp(0.0, 1.0),
                            heightFactor: 1,
                            child: Container(color: AppColors.orange),
                          ),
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

  Widget _dot(double size, Color color) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter old) => old.color != color;
}