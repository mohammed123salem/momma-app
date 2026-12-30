import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/helpers.dart';

// زخرفة الغرزة: معيّنات جوا بعض بخط متقطع.
// إذا animate = true بتنرسم غرزة غرزة، كأنها بتتطرز قدامك.
class StitchPattern extends StatefulWidget {
  const StitchPattern({
    super.key,
    required this.radii,
    this.center = AlignmentDirectional.center,
    this.strokeWidth = 7,
    this.animate = false,
    this.colors = const [
      AppColors.butter,
      AppColors.brandLight,
      Colors.white,
      AppColors.brandLight,
    ],
  });

  final List<double> radii;
  final AlignmentGeometry center;
  final double strokeWidth;
  final bool animate;
  final List<Color> colors;

  @override
  State<StitchPattern> createState() => _StitchPatternState();
}

class _StitchPatternState extends State<StitchPattern>
    with SingleTickerProviderStateMixin {
  // القيمة بتمشي من 0 (ولا غرزة) لـ 1 (كل الغرز).
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final CurvedAnimation _progress =
      CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.animate && !reduceMotion(context)) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: CustomPaint(
        painter: _StitchPainter(
          progress: _progress,
          radii: widget.radii,
          center: widget.center.resolve(Directionality.of(context)),
          strokeWidth: widget.strokeWidth,
          colors: widget.colors,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _StitchPainter extends CustomPainter {
  // repaint: كل ما تتغير قيمة الحركة بتنرسم الزخرفة من جديد.
  _StitchPainter({
    required this.progress,
    required this.radii,
    required this.center,
    required this.strokeWidth,
    required this.colors,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final List<double> radii;
  final Alignment center;
  final double strokeWidth;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = center.alongSize(size);
    final step = strokeWidth * 1.6; // غرزة + فراغ

    for (var i = 0; i < radii.length; i++) {
      final r = radii[i];
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..strokeWidth = strokeWidth;

      final corners = [
        Offset(c.dx, c.dy - r),
        Offset(c.dx + r, c.dy),
        Offset(c.dx, c.dy + r),
        Offset(c.dx - r, c.dy),
      ];

      for (var side = 0; side < 4; side++) {
        final start = corners[side];
        final line = corners[(side + 1) % 4] - start;
        final length = line.distance;
        final direction = line / length;
        final visible = length * progress.value;
        for (var d = 0.0; d < visible; d += step) {
          final end = d + strokeWidth > visible ? visible : d + strokeWidth;
          if (end - d < strokeWidth * 0.6) continue; // بقايا غرزة عند الزاوية
          canvas.drawLine(start + direction * d, start + direction * end, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_StitchPainter old) =>
      old.center != center || old.progress != progress;
}
