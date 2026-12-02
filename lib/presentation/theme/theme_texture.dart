import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme_presets.dart';

/// 页面底纹：只铺在页面背景上，卡片会盖住它。
///
/// 放在 MaterialApp 的 builder 里，所有路由共享同一层纸。
class ThemeBackdrop extends StatelessWidget {
  const ThemeBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>();
    final preset = palette?.preset ?? AppThemePreset.indigo;
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _BackdropPainter(
        preset: preset,
        background: Theme.of(context).scaffoldBackgroundColor,
        ink: scheme.primary,
        opacity: preset.textureOpacity(Theme.of(context).brightness),
      ),
      child: const SizedBox.expand(),
    );
  }
}

/// 抬头小景：概览头部右上角的一枚主题图形。
class ThemeVignette extends StatelessWidget {
  final double size;

  const ThemeVignette({super.key, this.size = 62});

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>();
    final preset = palette?.preset ?? AppThemePreset.indigo;
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _VignettePainter(
            preset: preset,
            stroke: scheme.primary,
            fill: scheme.tertiary,
          ),
        ),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  final AppThemePreset preset;
  final Color background;
  final Color ink;
  final double opacity;

  const _BackdropPainter({
    required this.preset,
    required this.background,
    required this.ink,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    final color = ink.withValues(alpha: opacity);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // 以 360×720 为设计坐标，按 cover 缩放，铺满整屏。
    final scale = math.max(size.width / 360, size.height / 720);
    canvas.save();
    canvas.translate(
      (size.width - 360 * scale) / 2,
      (size.height - 720 * scale) / 2,
    );
    canvas.scale(scale);
    _paintTexture(canvas, stroke, fill);
    canvas.restore();
  }

  void _paintTexture(Canvas canvas, Paint stroke, Paint fill) {
    switch (preset) {
      case AppThemePreset.indigo:
        _circle(canvas, stroke, 332, 96, 54);
        _circle(canvas, stroke, 332, 96, 78);
        _circle(canvas, stroke, 332, 96, 102);
        _circle(canvas, stroke, 10, 560, 46);
        _circle(canvas, stroke, 10, 560, 68);
        for (final point in const [
          Offset(332, 42),
          Offset(332, 150),
          Offset(278, 96),
          Offset(386, 96),
        ]) {
          canvas.drawCircle(point, 1.8, fill);
        }
      case AppThemePreset.celadon:
        _polyline(canvas, stroke, const [
          Offset(-10, 110),
          Offset(42, 136),
          Offset(60, 122),
          Offset(104, 152),
          Offset(138, 142),
          Offset(178, 170),
          Offset(208, 152),
          Offset(260, 174),
        ]);
        _polyline(canvas, stroke, const [
          Offset(162, 142),
          Offset(154, 200),
          Offset(180, 232),
          Offset(168, 278),
          Offset(198, 312),
        ]);
        _polyline(canvas, stroke, const [
          Offset(180, 200),
          Offset(234, 212),
          Offset(256, 248),
          Offset(304, 256),
        ]);
        _polyline(canvas, stroke, const [
          Offset(-10, 420),
          Offset(34, 402),
          Offset(64, 424),
          Offset(102, 410),
          Offset(128, 436),
          Offset(172, 424),
          Offset(208, 454),
        ]);
        _polyline(canvas, stroke, const [
          Offset(120, 400),
          Offset(106, 454),
          Offset(126, 484),
          Offset(116, 528),
        ]);
        _polyline(canvas, stroke, const [
          Offset(240, 470),
          Offset(280, 454),
          Offset(314, 476),
          Offset(360, 464),
        ]);
        _polyline(canvas, stroke, const [
          Offset(-10, 680),
          Offset(50, 660),
          Offset(90, 684),
          Offset(134, 668),
          Offset(170, 690),
          Offset(220, 676),
          Offset(260, 696),
          Offset(320, 678),
        ]);
      case AppThemePreset.gilt:
        _polygon(canvas, fill, const [
          Offset(46, 132),
          Offset(62, 125),
          Offset(70, 139),
          Offset(58, 149),
        ]);
        _polygon(canvas, fill, const [
          Offset(300, 210),
          Offset(313, 214),
          Offset(314, 228),
          Offset(299, 230),
          Offset(295, 218),
        ]);
        _polygon(canvas, fill, const [
          Offset(90, 330),
          Offset(108, 333),
          Offset(113, 348),
          Offset(97, 356),
          Offset(86, 344),
        ]);
        _polygon(canvas, fill, const [
          Offset(270, 470),
          Offset(286, 464),
          Offset(295, 477),
          Offset(284, 488),
        ]);
        _polygon(canvas, fill, const [
          Offset(60, 590),
          Offset(74, 595),
          Offset(76, 609),
          Offset(61, 612),
          Offset(56, 599),
        ]);
        _polygon(canvas, fill, const [
          Offset(210, 640),
          Offset(227, 636),
          Offset(234, 650),
          Offset(221, 659),
        ]);
      case AppThemePreset.sky:
        canvas.drawPath(_wave(140, 22), stroke);
        canvas.drawPath(_wave(176, 15), stroke);
        canvas.drawPath(_wave(520, 20), stroke);
        canvas.drawPath(_wave(556, 13), stroke);
        _circle(canvas, stroke, 304, 86, 42);
      case AppThemePreset.mint:
        _leaf(
          canvas,
          stroke,
          const Offset(44, 150),
          const Offset(58, 132),
          const Offset(78, 132),
          const Offset(86, 148),
          const Offset(70, 160),
          const Offset(54, 160),
        );
        _leaf(
          canvas,
          stroke,
          const Offset(78, 176),
          const Offset(74, 154),
          const Offset(88, 138),
          const Offset(108, 138),
          const Offset(110, 158),
          const Offset(98, 172),
        );
        _leaf(
          canvas,
          stroke,
          const Offset(286, 260),
          const Offset(302, 246),
          const Offset(320, 250),
          const Offset(324, 266),
          const Offset(308, 274),
          const Offset(294, 272),
        );
        _leaf(
          canvas,
          stroke,
          const Offset(252, 300),
          const Offset(250, 280),
          const Offset(264, 266),
          const Offset(282, 268),
          const Offset(282, 286),
          const Offset(270, 298),
        );
        _leaf(
          canvas,
          stroke,
          const Offset(60, 470),
          const Offset(74, 452),
          const Offset(94, 452),
          const Offset(102, 468),
          const Offset(86, 480),
          const Offset(70, 480),
        );
        _leaf(
          canvas,
          stroke,
          const Offset(300, 560),
          const Offset(316, 546),
          const Offset(334, 550),
          const Offset(338, 566),
          const Offset(322, 574),
          const Offset(308, 572),
        );
        _leaf(
          canvas,
          stroke,
          const Offset(200, 660),
          const Offset(214, 644),
          const Offset(232, 646),
          const Offset(238, 662),
          const Offset(224, 672),
          const Offset(210, 670),
        );
      case AppThemePreset.sunset:
        canvas.drawCircle(const Offset(300, 170), 54, fill);
        _line(canvas, stroke, -20, 560, 380, 560);
        _line(canvas, stroke, 40, 596, 150, 596);
        _line(canvas, stroke, 210, 596, 320, 596);
        _line(canvas, stroke, 80, 632, 150, 632);
        _line(canvas, stroke, 210, 632, 280, 632);
        _line(canvas, stroke, -20, 680, 380, 680);
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) =>
      oldDelegate.preset != preset ||
      oldDelegate.background != background ||
      oldDelegate.ink != ink ||
      oldDelegate.opacity != opacity;
}

class _VignettePainter extends CustomPainter {
  final AppThemePreset preset;
  final Color stroke;
  final Color fill;

  const _VignettePainter({
    required this.preset,
    required this.stroke,
    required this.fill,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 72;
    canvas.save();
    canvas.scale(scale);

    final line = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final soft = Paint()
      ..color = fill.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    final solid = Paint()
      ..color = fill
      ..style = PaintingStyle.fill;
    _paintMotif(canvas, line, soft, solid);

    canvas.restore();
  }

  void _paintMotif(Canvas canvas, Paint line, Paint soft, Paint solid) {
    switch (preset) {
      case AppThemePreset.indigo:
        _circle(canvas, line, 36, 36, 25);
        _circle(canvas, line, 36, 36, 18);
        _circle(canvas, line, 36, 36, 11);
        canvas.drawCircle(const Offset(36, 36), 3.2, solid);
        for (final point in const [
          Offset(36, 6.5),
          Offset(65.5, 36),
          Offset(36, 65.5),
          Offset(6.5, 36),
        ]) {
          canvas.drawCircle(point, 1.6, solid);
        }
      case AppThemePreset.celadon:
        final vase = Path()
          ..moveTo(32, 8)
          ..lineTo(40, 8)
          ..lineTo(40, 15)
          ..cubicTo(40, 20, 50, 22, 50, 35)
          ..cubicTo(50, 46, 44, 52, 36, 52)
          ..cubicTo(28, 52, 22, 46, 22, 35)
          ..cubicTo(22, 22, 32, 20, 32, 15)
          ..close();
        canvas.drawPath(vase, soft);
        canvas.drawPath(vase, line);
        _line(canvas, line, 27, 52, 45, 52);
        final crackle = Path()
          ..moveTo(31, 24)
          ..lineTo(35, 31)
          ..lineTo(32, 37)
          ..lineTo(38, 42);
        canvas.drawPath(crackle, line);
      case AppThemePreset.gilt:
        _circle(canvas, line, 36, 36, 25);
        final hole = RRect.fromRectAndRadius(
          const Rect.fromLTWH(29.5, 29.5, 13, 13),
          const Radius.circular(1.6),
        );
        canvas.drawRRect(hole, soft);
        canvas.drawRRect(hole, line);
        final highlight = Path()
          ..moveTo(20, 23)
          ..cubicTo(24, 18, 30, 15, 36, 14);
        canvas.drawPath(
          highlight,
          Paint()
            ..color = stroke
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round,
        );
      case AppThemePreset.sky:
        canvas.drawCircle(const Offset(48, 24), 10, soft);
        final cloud = Path()
          ..moveTo(12, 52)
          ..cubicTo(12, 45, 18, 40, 25, 40)
          ..cubicTo(28, 32, 39, 30, 44, 37)
          ..cubicTo(52, 36, 58, 41, 58, 48)
          ..cubicTo(58, 54, 53, 58, 45, 58)
          ..lineTo(24, 58)
          ..cubicTo(17, 58, 12, 56, 12, 52)
          ..close();
        canvas.drawPath(
          cloud,
          Paint()
            ..color = fill.withValues(alpha: 0.1)
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(cloud, line);
      case AppThemePreset.mint:
        final stem = Path()
          ..moveTo(36, 64)
          ..cubicTo(36, 46, 37, 32, 41, 20);
        canvas.drawPath(stem, line);
        final topLeaf = _leafPath(
          const Offset(40, 26),
          const Offset(31, 24),
          const Offset(26, 18),
          const Offset(26, 10),
          const Offset(35, 11),
          const Offset(40, 17),
        );
        canvas.drawPath(topLeaf, soft);
        canvas.drawPath(topLeaf, line);
        final leaves = [
          _leafPath(
            const Offset(40, 26),
            const Offset(49, 24),
            const Offset(54, 18),
            const Offset(54, 10),
            const Offset(45, 11),
            const Offset(40, 17),
          ),
          _leafPath(
            const Offset(38, 40),
            const Offset(30, 39),
            const Offset(25, 34),
            const Offset(25, 26),
            const Offset(33, 27),
            const Offset(38, 32),
          ),
          _leafPath(
            const Offset(38, 40),
            const Offset(46, 39),
            const Offset(51, 34),
            const Offset(51, 26),
            const Offset(43, 27),
            const Offset(38, 32),
          ),
          _leafPath(
            const Offset(37, 52),
            const Offset(30, 51),
            const Offset(26, 47),
            const Offset(26, 40),
            const Offset(33, 41),
            const Offset(37, 45),
          ),
        ];
        for (final leaf in leaves) {
          canvas.drawPath(leaf, line);
        }
        canvas.drawCircle(const Offset(36, 64), 2, solid);
      case AppThemePreset.sunset:
        final sun = Path()
          ..moveTo(20, 46)
          ..arcTo(
            Rect.fromCircle(center: const Offset(36, 46), radius: 16),
            math.pi,
            math.pi,
            false,
          )
          ..close();
        canvas.drawPath(sun, soft);
        _line(canvas, line, 8, 46, 64, 46);
        _line(canvas, line, 22, 55, 50, 55);
        _line(canvas, line, 30, 63, 42, 63);
    }
  }

  @override
  bool shouldRepaint(_VignettePainter oldDelegate) =>
      oldDelegate.preset != preset ||
      oldDelegate.stroke != stroke ||
      oldDelegate.fill != fill;
}

void _circle(Canvas canvas, Paint paint, double x, double y, double radius) {
  canvas.drawCircle(Offset(x, y), radius, paint);
}

void _line(
  Canvas canvas,
  Paint paint,
  double x1,
  double y1,
  double x2,
  double y2,
) {
  canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
}

void _polyline(Canvas canvas, Paint paint, List<Offset> points) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (final point in points.skip(1)) {
    path.lineTo(point.dx, point.dy);
  }
  canvas.drawPath(path, paint);
}

void _polygon(Canvas canvas, Paint paint, List<Offset> points) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (final point in points.skip(1)) {
    path.lineTo(point.dx, point.dy);
  }
  path.close();
  canvas.drawPath(path, paint);
}

Path _wave(double y, double amplitude) {
  final path = Path()..moveTo(-20, y);
  var up = true;
  for (var x = -20.0; x < 380; x += 88) {
    path.quadraticBezierTo(
      x + 44,
      up ? y - amplitude : y + amplitude,
      x + 88,
      y,
    );
    up = !up;
  }
  return path;
}

void _leaf(
  Canvas canvas,
  Paint paint,
  Offset start,
  Offset control1,
  Offset control2,
  Offset end,
  Offset back1,
  Offset back2,
) {
  canvas.drawPath(
    _leafPath(start, control1, control2, end, back1, back2),
    paint,
  );
}

Path _leafPath(
  Offset start,
  Offset control1,
  Offset control2,
  Offset end,
  Offset back1,
  Offset back2,
) {
  return Path()
    ..moveTo(start.dx, start.dy)
    ..cubicTo(
      control1.dx,
      control1.dy,
      control2.dx,
      control2.dy,
      end.dx,
      end.dy,
    )
    ..cubicTo(back1.dx, back1.dy, back2.dx, back2.dy, start.dx, start.dy)
    ..close();
}
