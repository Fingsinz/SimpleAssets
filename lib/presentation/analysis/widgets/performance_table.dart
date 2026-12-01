import 'package:flutter/material.dart';

import '../../../domain/entities/performance.dart';
import '../../common/numeric_text.dart';
import '../../theme/app_colors.dart';

/// 收益明细：先把收益额立成主数字，其余四项退成一条无框指标带。
///
/// 只保留一条横发丝线；不再给每个单元格各画一条顶边。
class PerformanceTable extends StatelessWidget {
  final List<PeriodicPerformance> rows;

  const PerformanceTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final item = rows.isEmpty ? null : rows.first;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '收益明细',
                  style: Theme.of(context).textTheme.titleSmall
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
              _buildContent(context, item),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, PeriodicPerformance item) {
    final scheme = Theme.of(context).colorScheme;
    final profitColor = AppColors.change(context, item.gain.toDouble());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 9, bottom: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '收益额',
                style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: MoneyText(
                  value: item.gain,
                  showSign: true,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                    color: profitColor,
                  ),
                  symbolScale: 0.52,
                  symbolOpacity: 0.7,
                ),
              ),
            ],
          ),
        ),
        Container(height: 1, color: scheme.outlineVariant),
        Padding(
          padding: const EdgeInsets.only(top: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _cell(
                context,
                label: '直接收益率',
                value: _percent(context, item.directReturnRate),
              ),
              _cell(
                context,
                label: '年化',
                value: _percent(context, item.annualizedRate),
              ),
              _cell(
                context,
                label: 'TWR',
                value: _percent(context, item.twrRate),
              ),
              _cell(
                context,
                label: '最大回撤',
                value: _percent(context, item.maxDrawdown, drawdown: true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cell(
    BuildContext context, {
    required String label,
    required Widget value,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: value,
            ),
          ],
        ),
      ),
    );
  }

  Widget _percent(
    BuildContext context,
    double? value, {
    bool drawdown = false,
  }) {
    final color = value == null || value == 0
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : drawdown
        ? AppColors.loss(context)
        : AppColors.change(context, value);
    return PercentText(
      value: value,
      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
    );
  }
}
