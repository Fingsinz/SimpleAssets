import 'package:decimal/decimal.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/portfolio_summary.dart';
import '../../common/numeric_text.dart';
import '../../theme/app_colors.dart';

/// 资产配置卡：圆环 + 单列品类图例。
///
/// 不再在卡片内重复「资产配置」标题与「合计」说明，负债也不进圆环。
class AllocationChart extends StatelessWidget {
  final List<CategoryAllocation> allocations;

  const AllocationChart({super.key, required this.allocations});

  @override
  Widget build(BuildContext context) {
    final positive = allocations
        .where((allocation) => allocation.marketValue > Decimal.zero)
        .toList();
    final liability = allocations
        .where((allocation) => allocation.marketValue < Decimal.zero)
        .toList();
    if (positive.isEmpty && liability.isEmpty) return const SizedBox.shrink();

    final total = positive.fold(
      Decimal.zero,
      (sum, item) => sum + item.marketValue,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 136,
                  height: 136,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 48,
                          startDegreeOffset: -90,
                          borderData: FlBorderData(show: false),
                          sections: [
                            for (var i = 0; i < positive.length; i++)
                              _section(context, positive[i], i),
                          ],
                        ),
                      ),
                      MoneyText(
                        value: total,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        compact: true,
                        symbolScale: 0.74,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    key: const Key('allocation-legend-grid'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < positive.length; i++) ...[
                        if (i > 0) const SizedBox(height: 5),
                        _LegendRow(
                          allocation: positive[i],
                          color: AppColors.categoryColor(
                            context,
                            positive[i].categoryId,
                            i,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (liability.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (var i = 0; i < liability.length; i++)
                _LiabilityRow(
                  allocation: liability[i],
                  color: AppColors.categoryColor(
                    context,
                    liability[i].categoryId,
                    positive.length + i,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  PieChartSectionData _section(
    BuildContext context,
    CategoryAllocation allocation,
    int index,
  ) {
    return PieChartSectionData(
      value: allocation.marketValue.toDouble(),
      color: AppColors.categoryColor(context, allocation.categoryId, index),
      radius: 24,
      showTitle: false,
    );
  }
}

class _LegendRow extends StatelessWidget {
  final CategoryAllocation allocation;
  final Color color;

  const _LegendRow({required this.allocation, required this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            allocation.categoryName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${allocation.percentage.toStringAsFixed(1)}%',
          maxLines: 1,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// 负债不进圆环，单独一行显示负值；占比显示「—」。
class _LiabilityRow extends StatelessWidget {
  final CategoryAllocation allocation;
  final Color color;

  const _LiabilityRow({required this.allocation, required this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              allocation.categoryName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
            ),
          ),
          MoneyText(
            value: allocation.marketValue,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
            symbolScale: 0.78,
          ),
          const SizedBox(width: 10),
          Text(
            '—',
            style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
