import 'package:flutter/material.dart';

/// EKG kâğıdı ızgarası (ince ve kalın çizgiler).
class EcgGridPainter extends CustomPainter {
  EcgGridPainter({required this.color, this.big = 40, this.small = 8});
  final Color color;
  final double big;
  final double small;

  @override
  void paint(Canvas canvas, Size size) {
    final fine = Paint()
      ..color = color.withAlpha(110)
      ..strokeWidth = 1;
    final bold = Paint()
      ..color = color
      ..strokeWidth = 1;
    if (small > 0) {
      for (double x = 0; x <= size.width; x += small) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), fine);
      }
      for (double y = 0; y <= size.height; y += small) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), fine);
      }
    }
    for (double x = 0; x <= size.width; x += big) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), bold);
    }
    for (double y = 0; y <= size.height; y += big) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), bold);
    }
  }

  @override
  bool shouldRepaint(EcgGridPainter old) => old.color != color || old.big != big || old.small != small;
}

/// Kalp ritmi çizgisi. [progress] 0–1 arası çizilen kısmı belirler.
class EcgTracePainter extends CustomPainter {
  EcgTracePainter({required this.color, this.progress = 1, this.strokeWidth = 3});
  final Color color;
  final double progress;
  final double strokeWidth;

  Path _beat(Size s) {
    final w = s.width;
    final h = s.height;
    final base = h * 0.62;
    final path = Path()..moveTo(0, base);
    // İki atım, genişliğe göre ölçeklenir.
    for (final start in [0.0, 0.5]) {
      double x(double f) => w * (start + f * 0.5);
      path
        ..lineTo(x(0.18), base)
        ..lineTo(x(0.22), base - h * 0.05)
        ..lineTo(x(0.26), base)
        ..lineTo(x(0.34), base)
        ..lineTo(x(0.37), base + h * 0.07)
        ..lineTo(x(0.42), base - h * 0.55)
        ..lineTo(x(0.48), base + h * 0.25)
        ..lineTo(x(0.52), base)
        ..lineTo(x(0.64), base)
        ..lineTo(x(0.70), base - h * 0.10)
        ..lineTo(x(0.78), base)
        ..lineTo(x(1.0), base);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final full = _beat(size);
    if (progress >= 1) {
      canvas.drawPath(full, paint);
      return;
    }
    final out = Path();
    for (final m in full.computeMetrics()) {
      out.addPath(m.extractPath(0, m.length * progress), Offset.zero);
    }
    canvas.drawPath(out, paint);
  }

  @override
  bool shouldRepaint(EcgTracePainter old) =>
      old.color != color || old.progress != progress || old.strokeWidth != strokeWidth;
}

/// Açılışta bir kez çizilen EKG çizgisi. Hareket azaltma açıksa hemen tam görünür.
class AnimatedEcgTrace extends StatefulWidget {
  const AnimatedEcgTrace({super.key, required this.color, this.height = 150});
  final Color color;
  final double height;

  @override
  State<AnimatedEcgTrace> createState() => _AnimatedEcgTraceState();
}

class _AnimatedEcgTraceState extends State<AnimatedEcgTrace> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: EcgTracePainter(color: widget.color, progress: Curves.easeOut.transform(_c.value)),
          ),
        ),
      ),
    );
  }
}
