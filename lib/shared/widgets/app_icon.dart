import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

/// Linien-Icons von „A Teller“, gezeichnet auf einem Raster von 24 × 24.
enum AppIcons {
  search('M4 11a7 7 0 1 0 14 0a7 7 0 1 0 -14 0zM16.5 16.5 21 21'),
  minus('M5 12h14'),
  plus('M12 5v14M5 12h14'),
  back('M15 5l-7 7 7 7'),
  next('M9 5l7 7-7 7'),
  close('M6 6l12 12M18 6 6 18'),
  check('M5 12.5l4.5 4.5L19 7.5'),
  heart(
    'M12 20s-7.5-4.6-7.5-10.2A4.3 4.3 0 0 1 12 7.2a4.3 4.3 0 0 1 7.5 2.6C19.5 15.400 12 20 12 20z',
  ),
  profile(
    'M8 8.5a4 4 0 1 0 8 0a4 4 0 1 0 -8 0zM4.500 20c1-4 4-5.500 7.500-5.500s6.500 1.500 7.500 5.500',
  ),
  plate(
    'M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0zM7 12a5 5 0 1 0 10 0a5 5 0 1 0 -10 0z',
  ),
  book(
    'M5 4.500h11a3 3 0 0 1 3 3v12H8a3 3 0 0 1-3-3zM5 16.500a3 3 0 0 1 3-3h11',
  ),
  camera(
    'M4 8h3.500L9 5.500h6L16.500 8H20v11H4zM8.5 13a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0z',
  ),
  pen('M5 19l1-4.500L16 4.500 19.500 8l-10 10z'),
  filter('M4 7h16M7 12h10M10 17h4'),
  shuffle(
    'M4 7h3.500l9 10H20M4 17h3.500l2.500-2.800M14 9.800 16.500 7H20M17.500 4.500 20 7l-2.500 2.500M17.500 14.500 20 17l-2.500 2.500',
  ),
  more('M5.500 12h.01M12 12h.01M18.500 12h.01'),
  link(
    'M10 14a4 4 0 0 0 6 .4l3-3a4 4 0 0 0-5.700-5.700L12 7M14 10a4 4 0 0 0-6-.4l-3 3a4 4 0 0 0 5.700 5.700L12 17',
  ),
  timer(
    'M5 13.5a7 7 0 1 0 14 0a7 7 0 1 0 -14 0zM12 9.500v4l2.500 1.500M9.500 3.500h5',
  ),
  eye(
    'M2.500 12S6 5.500 12 5.500 21.500 12 21.500 12 18 18.500 12 18.500 2.500 12 2.500 12zM9 12a3 3 0 1 0 6 0a3 3 0 1 0 -6 0z',
  ),
  drag('M6 9h12M6 15h12'),
  trash('M5 7h14M9.500 7V4.500h5V7M7 7l.8 12.500h8.400L17 7'),
  globe(
    'M3.5 12a8.5 8.5 0 1 0 17 0a8.5 8.5 0 1 0 -17 0zM3.500 12h17M12 3.500c5 5.500 5 11.500 0 17-5-5.500-5-11.500 0-17z',
  ),
  signOut('M14 5H5v14h9M10 12h10.500M17 8.500l3.500 3.500-3.500 3.500'),
  mail(
    'M5 5.5h14a2 2 0 0 1 2 2v9a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-9a2 2 0 0 1 2 -2zM3.500 7l8.500 6.500L20.500 7',
  ),
  cloud(
    'M7 18.500a4.500 4.500 0 0 1-.5-9A6 6 0 0 1 18 10.500a4 4 0 0 1-.5 8M12 20v-7M9 15.500l3-3 3 3',
  ),
  offline(
    'M3 9c5.500-5 12.500-5 18 0M6.500 13c3.500-3 7.500-3 11 0M12 17.500h.01M4 4l16 16',
  ),
  leaf('M5 19C4 10 9 4.500 20 4c.5 11-5 16-13 14.500M5 19c2-5 5-8 9-10'),
  carrot(
    'M4 20c1-6 4-11 8-12 3 0 4 2 4 4-1 4-6 7-12 8zM14 8c0-3 2-4 4-4.500M15.500 9c3 0 4-1 5-3M8.500 13l2 2M11.500 10.500l2 2',
  ),
  glutenFree(
    'M12 21V8M12 12c-3 0-4-2-4-4 3 0 4 2 4 4zM12 12c3 0 4-2 4-4-3 0-4 2-4 4zM12 17c-3 0-4-2-4-4 3 0 4 2 4 4zM12 17c3 0 4-2 4-4-3 0-4 2-4 4zM12 8c-1.500-2-1-4 0-5 1 1 1.500 3 0 5zM4 4l16 16',
  );

  const AppIcons(this.data);

  /// SVG-Pfad.
  final String data;
}

/// Zeichnet ein [AppIcons] in der Farbe der Umgebung. Rein dekorativ: Den
/// Namen für Screenreader trägt das Bedienelement.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    this.size = 24,
    this.color,
    this.strokeWidth = 2,
    this.filled = false,
    super.key,
  });

  final AppIcons icon;
  final double size;
  final Color? color;
  final double strokeWidth;
  final bool filled;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(
      icon,
      color ??
          IconTheme.of(context).color ??
          DefaultTextStyle.of(context).style.color!,
      icon == AppIcons.more ? 3 : strokeWidth,
      filled: filled,
    ),
  );
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.icon, this.color, this.strokeWidth, {required this.filled});

  static final _paths = <AppIcons, Path>{};

  final AppIcons icon;
  final Color color;
  final double strokeWidth;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _paths[icon] ??= parseSvgPathData(icon.data);
    canvas.scale(size.width / 24);
    if (filled) canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.filled != filled;
}
