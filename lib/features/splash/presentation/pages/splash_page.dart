import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/features/auth/data/sources/auth_local_data_source.dart';
import 'package:plotline_mobile/features/intro/presentation/pages/intro_page.dart';
import 'package:plotline_mobile/features/main_page.dart';
import 'package:plotline_mobile/service_locator.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const _wordMarkPlot = 'PLOT';
  static const _wordMarkLine = 'LINE';

  late final AnimationController _animationController;
  late final Animation<double> _arcDraw;
  late final Animation<double> _arcFlatten;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Phase 1: The narrative tension curve draws left-to-right.
    _arcDraw = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.52, curve: Curves.easeOutCubic),
    );

    // Phase 2: The curve resolves/flattens into a razor-thin baseline.
    _arcFlatten = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.60, 0.96, curve: Curves.easeInOutCubic),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _checkAuthAndNavigate();
    });
  }

  Future<void> _checkAuthAndNavigate() async {
    final authFuture = sl<AuthLocalDataSource>().getAuth();

    // Allow Android's native splash exit transition to finish.
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    // Start the PlotLine animation only after the native splash exits.
    await Future.wait([
      _animationController.forward(),
      Future.delayed(const Duration(milliseconds: 2200)),
    ]);

    final auth = await authFuture;

    if (!mounted) return;

    final nextPage = auth != null ? const MainPage() : const IntroPage();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextPage,
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedWord(
    String text, {
    required int indexOffset,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(text.length, (i) {
        final idx = indexOffset + i;
        final start = 0.16 + (idx * 0.045);
        final end = (start + 0.34).clamp(0.0, 1.0);
        final t = Curves.easeOutQuart.transform(
          ((_animationController.value - start) / (end - start))
              .clamp(0.0, 1.0),
        );

        return Transform.translate(
          offset: Offset(0, (1 - t) * 42),
          child: Opacity(
            opacity: t,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.5),
              child: Text(
                text[i],
                style: TextStyle(
                  fontSize: 32,
                  height: 1.0,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3.2,
                  color: color,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final primaryColor = context.theme.colorScheme.primary;
    final bgColor = context.theme.scaffoldBackgroundColor;
    final fgColor = isDark ? const Color(0xFFF5F5F4) : const Color(0xFF0A0A0A);

    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, _) {
              return SizedBox(
                width: 280,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Staggered kinetic wordmark masked cleanly along the baseline.
                    ClipRect(
                      child: SizedBox(
                        height: 44,
                        child: MediaQuery(
                          data: MediaQuery.of(
                            context,
                          ).copyWith(textScaler: TextScaler.noScaling),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildAnimatedWord(
                                _wordMarkPlot,
                                indexOffset: 0,
                                color: fgColor,
                              ),
                              _buildAnimatedWord(
                                _wordMarkLine,
                                indexOffset: _wordMarkPlot.length,
                                color: primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Custom bezier story arc that draws then resolves flat.
                    CustomPaint(
                      size: const Size(240, 34),
                      painter: _PlotLineArcPainter(
                        drawProgress: _arcDraw.value,
                        flattenProgress: _arcFlatten.value,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PlotLineArcPainter extends CustomPainter {
  const _PlotLineArcPainter({
    required this.drawProgress,
    required this.flattenProgress,
    required this.color,
  });

  final double drawProgress;
  final double flattenProgress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (drawProgress <= 0.001) return;

    final w = size.width;
    final baselineY = size.height * 0.78;
    // Amplitude collapses smoothly to 0 during Phase 2.
    final amp = (1.0 - flattenProgress) * (size.height * 0.68);

    // Classic 3-act narrative curve: setup -> rising action -> climax -> drop.
    final path = Path()
      ..moveTo(0, baselineY)
      ..cubicTo(
        w * 0.22,
        baselineY,
        w * 0.34,
        baselineY - amp * 0.35,
        w * 0.48,
        baselineY - amp * 0.55,
      )
      ..cubicTo(
        w * 0.62,
        baselineY - amp * 0.75,
        w * 0.70,
        baselineY - amp * 1.15,
        w * 0.78,
        baselineY - amp * 0.92,
      )
      ..cubicTo(
        w * 0.86,
        baselineY - amp * 0.68,
        w * 0.92,
        baselineY,
        w,
        baselineY,
      );

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;

    final metric = metrics.first;
    final length = metric.length * drawProgress;
    final extracted = metric.extractPath(0, length);

    final alpha = ui.lerpDouble(1.0, 0.72, flattenProgress) ?? 0.72;
    final strokeWidth = ui.lerpDouble(2.2, 1.4, flattenProgress) ?? 1.4;

    final strokePaint = Paint()
      ..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(extracted, strokePaint);

    // Luminous leading dot while actively drawing the curve.
    if (drawProgress < 1.0 || flattenProgress < 0.35) {
      final tangent = metric.getTangentForOffset(length);
      if (tangent != null) {
        final dotFade = drawProgress < 1.0
            ? 1.0
            : (1.0 - (flattenProgress / 0.35));
        final headPaint = Paint()
          ..color = color.withValues(alpha: dotFade.clamp(0.0, 1.0))
          ..style = PaintingStyle.fill;
        canvas.drawCircle(tangent.position, 2.8, headPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PlotLineArcPainter oldDelegate) {
    return oldDelegate.drawProgress != drawProgress ||
        oldDelegate.flattenProgress != flattenProgress ||
        oldDelegate.color != color;
  }
}