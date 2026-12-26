import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'theme.dart';

class LoveScene extends StatelessWidget {
  const LoveScene({super.key, required this.theme});

  final LoveTheme theme;

  @override
  Widget build(BuildContext context) {
    final palette = LovePalette.of(theme);
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [palette.bg2, palette.bg],
              ),
            ),
          ),
          CustomPaint(painter: _ScenePainter(theme: theme)),
          _Bokeh(
            size: 140,
            left: 18,
            top: 90,
            color: palette.pink.withValues(alpha: 0.38),
          ),
          _Bokeh(
            size: 90,
            right: 28,
            top: 180,
            color: const Color(0xFF7B5CFF).withValues(alpha: 0.28),
          ),
          _Bokeh(
            size: 170,
            left: 120,
            bottom: 40,
            color: palette.pink2.withValues(alpha: 0.22),
          ),
        ],
      ),
    );
  }
}

class _Bokeh extends StatelessWidget {
  const _Bokeh({
    required this.size,
    required this.color,
    this.left,
    this.right,
    this.top,
    this.bottom,
  });

  final double size;
  final Color color;
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [BoxShadow(color: color, blurRadius: 40, spreadRadius: 8)],
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({required this.theme});
  final LoveTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final light = theme == LoveTheme.light;
    final opacity = light ? 0.18 : 0.42;
    final paint = Paint()
      ..color = (light ? const Color(0xFFFFD6E8) : const Color(0xFF3A1848)).withValues(alpha: opacity);
    canvas.drawRect(Offset.zero & size, paint);

    final moon = Paint()
      ..color = const Color(0xFFFFD0E4).withValues(alpha: light ? 0.55 : 0.55);
    canvas.drawCircle(Offset(size.width * 0.78, size.height * 0.16), 46, moon);

    final hill = Path()
      ..moveTo(0, size.height * 0.62)
      ..cubicTo(
        size.width * 0.2,
        size.height * 0.54,
        size.width * 0.4,
        size.height * 0.7,
        size.width * 0.62,
        size.height * 0.6,
      )
      ..cubicTo(
        size.width * 0.8,
        size.height * 0.52,
        size.width * 0.92,
        size.height * 0.66,
        size.width,
        size.height * 0.58,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      hill,
      Paint()
        ..color = (light ? const Color(0xFFE8B7CC) : const Color(0xFF241028))
            .withValues(alpha: light ? 0.55 : opacity + 0.2),
    );

    _couple(
      canvas,
      Offset(size.width * 0.46, size.height * 0.58),
      light ? 0.18 : opacity + 0.25,
    );
  }

  void _couple(Canvas canvas, Offset origin, double opacity) {
    final fill = Paint()..color = const Color(0xFF120814).withValues(alpha: opacity);
    canvas.drawCircle(origin, 11, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: origin + const Offset(0, 38), width: 28, height: 58),
        const Radius.circular(10),
      ),
      fill,
    );
    final other = origin + const Offset(62, -4);
    canvas.drawCircle(other, 10, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: other + const Offset(0, 38), width: 26, height: 58),
        const Radius.circular(10),
      ),
      fill,
    );
    final arms = Paint()
      ..color = fill.color
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: origin + const Offset(31, 28), width: 50, height: 28),
      0.2,
      math.pi - 0.4,
      false,
      arms,
    );
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) =>
      oldDelegate.theme != theme;
}

class DefaultScenery extends StatelessWidget {
  const DefaultScenery({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      painter: _HeroPainter(),
      child: SizedBox.expand(),
    );
  }
}

class _HeroPainter extends CustomPainter {
  const _HeroPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5B2A62), Color(0xFFC45186), Color(0xFF2A1438)],
        ).createShader(rect),
    );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.24),
      28,
      Paint()..color = const Color(0xCCFFE0EE),
    );
    final hill = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.48, size.width * 0.55, size.height * 0.64)
      ..quadraticBezierTo(size.width * 0.8, size.height * 0.78, size.width, size.height * 0.58)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF3A1A40));
    final hill2 = Path()
      ..moveTo(0, size.height * 0.76)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.64, size.width * 0.7, size.height * 0.8)
      ..quadraticBezierTo(size.width * 0.88, size.height * 0.86, size.width, size.height * 0.74)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill2, Paint()..color = const Color(0xFF241028));

    final fill = Paint()..color = const Color(0xFF1A0C1C);
    final left = Offset(size.width * 0.44, size.height * 0.56);
    final right = Offset(size.width * 0.56, size.height * 0.55);
    canvas.drawCircle(left, 9, fill);
    canvas.drawCircle(right, 8.5, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: left + const Offset(0, 34), width: 22, height: 48),
        const Radius.circular(8),
      ),
      fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: right + const Offset(0, 34), width: 21, height: 48),
        const Radius.circular(8),
      ),
      fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FilmArt extends StatelessWidget {
  const FilmArt({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: const SizedBox(
        height: 180,
        width: double.infinity,
        child: CustomPaint(painter: _FilmPainter()),
      ),
    );
  }
}

class _FilmPainter extends CustomPainter {
  const _FilmPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF3A1848), Color(0xFF1A0C22)],
        ).createShader(rect),
    );
    final screen = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width / 2, size.height / 2 - 6), width: 210, height: 118),
      const Radius.circular(16),
    );
    canvas.drawRRect(screen, Paint()..color = const Color(0xFF0E0814));
    canvas.drawRRect(
      screen.deflate(12),
      Paint()..color = const Color(0x59FF4FA3),
    );
    final play = Path()
      ..moveTo(size.width / 2 - 12, size.height / 2 - 22)
      ..lineTo(size.width / 2 - 12, size.height / 2 + 14)
      ..lineTo(size.width / 2 + 20, size.height / 2 - 4)
      ..close();
    canvas.drawPath(play, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
