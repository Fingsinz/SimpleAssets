import 'package:flutter/material.dart';

import '../../../domain/entities/performance.dart';
import '../../common/numeric_text.dart';
import '../../theme/app_colors.dart';

/// 收益明细：固定展示所选期间的收益额、直接收益率、年化、TWR 与最大回撤。
///
/// 用 2×2 圆角网格代替横向表格，窄屏不再被截断。
class PerformanceTable extends StatelessWidget {
  final List<PeriodicPerformance> rows;

  const PerformanceTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final item = rows.isEmpty ? null : rows.first;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '收益明细',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (item != null)
                  Text(
                    item.key,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (item == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  '数据不足，至少需要两个估值点',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              _buildGrid(context, item),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context, PeriodicPerformance item) {
    final profitColor = AppColors.change(context, item.gain.toDouble());
    return Column(
      children: [
        _cell(
          context,
          label: '收益额',
          value: MoneyText(
            value: item.gain,
            showSign: true,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: profitColor,
            ),
          ),
          fullWidth: true,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _cell(
                context,
                label: '直接收益率',
                value: _percent(context, item.directReturnRate),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _cell(
                context,
                label: '年化',
                value: _percent(context, item.annualizedRate),
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _cell(
                context,
                label: 'TWR',
                value: _percent(context, item.twrRate),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _cell(
                context,
                label: '最大回撤',
                value: _percent(context, item.maxDrawdown, drawdown: true),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _cell(
    BuildContext context, {
    required String label,
    required Widget value,
    bool fullWidth = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: value,
          ),
        ],
      ),
    );
  }

  Widget _percent(
    BuildContext context,
    double? value, {
    bool drawdown = false,
  }) {
    final color = value == null
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : drawdown
        ? AppColors.loss(context)
        : AppColors.change(context, value);
    return PercentText(
      value: value,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}
