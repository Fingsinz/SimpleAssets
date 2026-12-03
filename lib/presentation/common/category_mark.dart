import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// 品类图标：14% 品类墨圆底 + 同色系压深线面图形。
///
/// 内置品类各有图形，自建品类统一落到「其他」。
class CategoryMark extends StatelessWidget {
  final String categoryId;
  final double size;

  /// 允许银行卡等彩色底面覆盖默认圆底色；为空时沿用品类墨 14% 圆底。
  final Color? backgroundColor;

  /// 允许在深色卡面上使用白色图形；为空时沿用可读的品类图形墨。
  final Color? foregroundColor;

  const CategoryMark({
    super.key,
    required this.categoryId,
    this.size = 40,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.categoryColor(context, categoryId);
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor ?? ink.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: CustomPaint(
          painter: _CategoryMarkPainter(
            icon: _iconFor(categoryId),
            color:
                foregroundColor ??
                AppColors.categoryIconInk(context, categoryId),
          ),
        ),
      ),
    );
  }
}

enum _CategoryIcon {
  cash,
  bond,
  fund,
  stock,
  etf,
  gold,
  custom,
  liability,
  other,
}

_CategoryIcon _iconFor(String id) {
  switch (id) {
    case 'cash':
      return _CategoryIcon.cash;
    case 'bond':
      return _CategoryIcon.bond;
    case 'fund':
      return _CategoryIcon.fund;
    case 'stock':
      return _CategoryIcon.stock;
    case 'etf':
      return _CategoryIcon.etf;
    case 'gold':
      return _CategoryIcon.gold;
    case 'custom':
      return _CategoryIcon.custom;
    case 'liability':
      return _CategoryIcon.liability;
    default:
      return _CategoryIcon.other;
  }
}

class _CategoryMarkPainter extends CustomPainter {
  final _CategoryIcon icon;
  final Color color;

  const _CategoryMarkPainter({required this.icon, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final iconSize = side * 0.52;
    final scale = iconSize / 24;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate((size.width - iconSize) / 2, (size.height - iconSize) / 2);
    canvas.scale(scale);
    _draw(canvas, stroke, fill);
    canvas.restore();
  }

  void _draw(Canvas canvas, Paint stroke, Paint fill) {
    switch (icon) {
      case _CategoryIcon.cash:
        _roundRect(canvas, stroke, 3, 6.5, 18, 11, 2.6);
        canvas.drawCircle(const Offset(12, 12), 2.7, fill);
        _line(canvas, stroke, 6.4, 12, 8, 12);
        _line(canvas, stroke, 16, 12, 17.6, 12);
        break;
      case _CategoryIcon.bond:
        _roundRect(canvas, stroke, 5, 3.5, 14, 17, 2.4);
        _line(canvas, stroke, 8.2, 8, 15.8, 8);
        _line(canvas, stroke, 8.2, 11.4, 13, 11.4);
        canvas.drawCircle(const Offset(15, 16.4), 2.4, fill);
        break;
      case _CategoryIcon.fund:
        canvas.drawCircle(const Offset(12, 12), 8.2, stroke);
        final wedge = Path()
          ..moveTo(12, 12)
          ..lineTo(12, 3.8)
          ..arcTo(
            Rect.fromCircle(center: const Offset(12, 12), radius: 8.2),
            -math.pi / 2,
            math.pi / 2,
            false,
          )
          ..close();
        canvas.drawPath(wedge, fill);
        break;
      case _CategoryIcon.stock:
        _line(canvas, stroke, 8, 3.8, 8, 20.2);
        _line(canvas, stroke, 16, 4.8, 16, 19.2);
        _roundRect(canvas, fill, 5.9, 8, 4.2, 6.8, 1);
        _roundRect(canvas, stroke, 13.9, 10.8, 4.2, 5.4, 1);
        break;
      case _CategoryIcon.etf:
        final basket = Path()
          ..moveTo(4, 9)
          ..lineTo(20, 9)
          ..lineTo(18.4, 18.2)
          ..quadraticBezierTo(18.29, 19.5, 17.2, 19.5)
          ..lineTo(6.8, 19.5)
          ..quadraticBezierTo(5.71, 19.5, 5.6, 18.2)
          ..close();
        canvas.drawPath(basket, stroke);
        _line(canvas, stroke, 8, 9, 9.6, 5.4);
        _line(canvas, stroke, 16, 9, 14.4, 5.4);
        _line(canvas, stroke, 8.5, 13.4, 15.5, 13.4);
        break;
      case _CategoryIcon.gold:
        final top = Path()
          ..moveTo(7.2, 8.8)
          ..lineTo(16.8, 8.8)
          ..lineTo(19.5, 14)
          ..lineTo(4.5, 14)
          ..close();
        canvas.drawPath(top, fill);
        final front = Path()
          ..moveTo(4.5, 14)
          ..lineTo(19.5, 14)
          ..lineTo(18, 18.2)
          ..lineTo(6, 18.2)
          ..close();
        canvas.drawPath(front, stroke);
        break;
      case _CategoryIcon.custom:
        final tag = Path()
          ..moveTo(20.59, 13.41)
          ..lineTo(11, 3.83)
          ..arcToPoint(
            const Offset(9.59, 3),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(5, 3)
          ..arcToPoint(
            const Offset(3, 5),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(3, 9.59)
          ..arcToPoint(
            const Offset(3.59, 11),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(13.17, 20.59)
          ..arcToPoint(
            const Offset(16, 20.59),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(20.59, 16)
          ..arcToPoint(
            const Offset(20.59, 13.41),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..close();
        canvas.drawPath(tag, stroke);
        canvas.drawCircle(const Offset(7.5, 7.5), 1.5, fill);
        break;
      case _CategoryIcon.liability:
        final receipt = Path()
          ..moveTo(6, 3.8)
          ..lineTo(18, 3.8)
          ..lineTo(18, 20.2)
          ..lineTo(15.6, 18.6)
          ..lineTo(13.2, 20.2)
          ..lineTo(10.8, 18.6)
          ..lineTo(8.4, 20)
          ..lineTo(6, 18.4)
          ..close();
        canvas.drawPath(receipt, stroke);
        final bold = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round;
        _line(canvas, bold, 9, 9, 15, 9);
        _line(canvas, stroke, 9, 13, 12.4, 13);
        break;
      case _CategoryIcon.other:
        _roundRect(canvas, stroke, 4, 4, 16, 16, 4.5);
        for (final x in const [8.4, 12.0, 15.6]) {
          canvas.drawCircle(Offset(x, 12), 1.45, fill);
        }
        break;
    }
  }

  @override
  bool shouldRepaint(_CategoryMarkPainter oldDelegate) =>
      oldDelegate.icon != icon || oldDelegate.color != color;
}

void _roundRect(
  Canvas canvas,
  Paint paint,
  double left,
  double top,
  double width,
  double height,
  double radius,
) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, width, height),
      Radius.circular(radius),
    ),
    paint,
  );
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
