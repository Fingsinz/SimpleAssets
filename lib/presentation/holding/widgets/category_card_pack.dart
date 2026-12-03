import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/asset_category.dart';
import '../../../domain/entities/asset_holding.dart';
import '../../common/category_mark.dart';
import '../../common/numeric_text.dart';
import '../../theme/app_colors.dart';

/// 品类卡包：纸套 + 露出的银行卡上沿 + 品类名 / 张数 / 合计。
class CategoryCardPack extends StatelessWidget {
  final AssetCategory category;
  final List<AssetHolding> holdings;
  final VoidCallback onTap;

  const CategoryCardPack({
    super.key,
    required this.category,
    required this.holdings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final categoryColor = AppColors.categoryColor(context, category.id);
    final base = AppColors.whiteLegibleInk(categoryColor);
    final total = holdings.fold(
      Decimal.zero,
      (sum, item) => sum + item.effectiveValue,
    );
    final minis = holdings.take(3).toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tileWidth = constraints.maxWidth;
            final miniWidth = (tileWidth - 32).clamp(96.0, 126.0);
            final miniHeight = miniWidth / 1.58;

            return Stack(
              children: [
                Positioned(
                  top: 15,
                  left: (tileWidth - miniWidth) / 2,
                  width: miniWidth,
                  height: miniHeight + 36,
                  child: _MiniDeck(
                    category: category,
                    minis: minis,
                    categoryColor: categoryColor,
                    base: base,
                    width: miniWidth,
                    height: miniHeight,
                  ),
                ),
                Positioned(
                  top: 0,
                  left: (tileWidth - 44) / 2,
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.outlineVariant,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 100,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      border: Border(
                        top: BorderSide(color: scheme.outlineVariant),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 14,
                          offset: const Offset(0, -8),
                        ),
                      ],
                    ),
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            height: 2,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  categoryColor.withValues(alpha: 0.55),
                                  categoryColor.withValues(alpha: 0),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              CategoryMark(categoryId: category.id, size: 24),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  category.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${holdings.length} 张',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          if (holdings.isEmpty)
                            Text(
                              '暂无卡片',
                              style: TextStyle(
                                fontSize: 11,
                                color: scheme.onSurfaceVariant,
                              ),
                            )
                          else
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: MoneyText(
                                  value: total,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  symbolScale: 0.72,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MiniDeck extends StatelessWidget {
  final AssetCategory category;
  final List<AssetHolding> minis;
  final Color categoryColor;
  final Color base;
  final double width;
  final double height;

  const _MiniDeck({
    required this.category,
    required this.minis,
    required this.categoryColor,
    required this.base,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (minis.isEmpty) {
      return Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: categoryColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: categoryColor.withValues(alpha: 0.28)),
          ),
          child: Icon(Icons.add_rounded, size: 22, color: categoryColor),
        ),
      );
    }

    final specs = switch (minis.length) {
      1 => const [(-1.0, 6.0, -0.05)],
      2 => const [(-7.0, 0.0, -0.07), (5.0, 8.0, 0.05)],
      _ => const [(-10.0, -2.0, -0.09), (0.0, 6.0, 0.0), (10.0, 14.0, 0.09)],
    };
    final top = Color.lerp(base, Colors.white, 0.10)!;
    final bottom = Color.lerp(base, Colors.black, 0.12)!;
    final edge = Color.lerp(base, Colors.black, 0.38)!;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (var i = specs.length - 1; i >= 0; i--)
          Transform.translate(
            offset: Offset(specs[i].$1, specs[i].$2),
            child: Transform.rotate(
              angle: specs[i].$3,
              child: _MiniBankCard(
                category: category,
                width: width,
                height: height,
                top: top,
                bottom: bottom,
                edge: edge,
              ),
            ),
          ),
      ],
    );
  }
}

class _MiniBankCard extends StatelessWidget {
  final AssetCategory category;
  final double width;
  final double height;
  final Color top;
  final Color bottom;
  final Color edge;

  const _MiniBankCard({
    required this.category,
    required this.width,
    required this.height,
    required this.top,
    required this.bottom,
    required this.edge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(color: edge, offset: const Offset(0, 2), blurRadius: 0),
          const BoxShadow(
            color: Color(0x38000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
          const BoxShadow(
            color: Color(0x22000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.08,
          vertical: height * 0.11,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 18,
              height: 13,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.32),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: Colors.white.withValues(alpha: 0.36)),
              ),
            ),
            const Spacer(),
            CategoryMark(
              categoryId: category.id,
              size: 14,
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white.withValues(alpha: 0.82),
            ),
          ],
        ),
      ),
    );
  }
}
