import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app_palette.dart';

/// Drehender Bogen um einen Teller, solange etwas läuft. Steht still, wenn das
/// Handy Animationen abschaltet.
class TurningRing extends StatefulWidget {
  const TurningRing({required this.size, required this.child, super.key});

  /// Durchmesser des Rings; [child] liegt mittig darin.
  final double size;
  final Widget child;

  @override
  State<TurningRing> createState() => _TurningRingState();
}

class _TurningRingState extends State<TurningRing>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        widget.child,
        Positioned.fill(
          child: RotationTransition(
            turns: _controller,
            child: CustomPaint(painter: _RingPainter()),
          ),
        ),
      ],
    ),
  );
}

class _RingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => canvas.drawArc(
    (Offset.zero & size).deflate(5),
    0,
    math.pi * 0.62,
    false,
    Paint()
      ..color = AppPalette.mustard.background
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round,
  );

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => false;
}
