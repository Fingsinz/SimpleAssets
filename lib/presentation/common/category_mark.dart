import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// 品类图标：浅色圆形底 + 品类单字。
///
/// 底色取品类墨的 14%，字色在浅色纸面上压深到可读；
/// 不再使用方印、压边或反白单字。
class CategoryMark extends StatelessWidget {
  final String categoryId;
  final String? displayName;
  final double size;

  const CategoryMark({
    super.key,
    required this.categoryId,
    this.displayName,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.categoryColor(context, categoryId);
    final glyph = AppColors.categoryGlyph(categoryId) ??
        _firstGlyph(displayName) ??
        '品';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: ExcludeSemantics(
        child: Text(
          glyph,
          style: TextStyle(
            color: AppColors.categoryGlyphInk(context, categoryId),
            fontSize: size * 0.36,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
      ),
    );
  }

  static String? _firstGlyph(String? label) {
    final trimmed = label?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed.characters.first;
  }
}
