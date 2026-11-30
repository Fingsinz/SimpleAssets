import 'package:flutter/material.dart';

import '../../../domain/entities/portfolio_summary.dart';
import '../../common/fade_on_change.dart';
import '../../common/numeric_text.dart';
import '../../theme/app_colors.dart';

/// 概览头部：纸面大数字、口径切换、涨跌行与三等分指标。
///
/// 不再使用品牌大色块、方印或水印；数字直接落在页面底色上。
class SummaryHeader extends StatefulWidget {
  final PortfolioSummary summary;
  final int staleCount;

  const SummaryHeader({
    super.key,
    required this.summary,
    this.staleCount = 0,
  });

  @override
  State<SummaryHeader> createState() => _SummaryHeaderState();
}

class _SummaryHeaderState extends State<SummaryHeader> {
  bool _showNetAssets = false;

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final scheme = Theme.of(context).colorScheme;
    final headline = _showNetAssets ? summary.netAssets : summary.totalAssets;
    final profitColor = AppColors.change(
      context,
      summary.totalProfit.toDouble(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _MetricToggle(
              showNetAssets: _showNetAssets,
              onChanged: (value) => setState(() => _showNetAssets = value),
            ),
            const Spacer(),
            if (widget.staleCount > 0)
              _StaleChip(count: widget.staleCount),
          ],
        ),
        const SizedBox(height: 14),
        FadeOnChange(
          valueKey: headline,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: MoneyText(
              value: headline,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 44,
                fontWeight: FontWeight.w700,
                letterSpacing: -1.4,
                height: 1.02,
              ),
              symbolScale: 0.5,
              symbolOpacity: 0.7,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            MoneyText(
              value: summary.totalProfit,
              showSign: true,
              style: TextStyle(
                color: profitColor,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              symbolScale: 0.8,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Text(
                '·',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
            PercentText(
              value: summary.totalReturnRate,
              style: TextStyle(
                color: profitColor,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.only(top: 14),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _metric(
                label: '总投入',
                value: MoneyText(
                  value: summary.totalInvested,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                  symbolScale: 0.74,
                ),
                labelColor: scheme.onSurfaceVariant,
              ),
              _metric(
                label: '累计收益',
                value: MoneyText(
                  value: summary.totalProfit,
                  showSign: true,
                  style: TextStyle(
                    color: profitColor,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                  symbolScale: 0.74,
                ),
                labelColor: scheme.onSurfaceVariant,
              ),
              _metric(
                label: '收益率',
                value: PercentText(
                  value: summary.totalReturnRate,
                  style: TextStyle(
                    color: profitColor,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                labelColor: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metric({
    required String label,
    required Widget value,
    required Color labelColor,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            style: TextStyle(color: labelColor, fontSize: 11),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: value,
          ),
        ],
      ),
    );
  }
}

/// 总资产 / 净资产口径切换。
class _MetricToggle extends StatelessWidget {
  final bool showNetAssets;
  final ValueChanged<bool> onChanged;

  const _MetricToggle({
    required this.showNetAssets,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('summary-metric-toggle'),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _option(
            key: const Key('summary-total-assets'),
            label: '总资产',
            selected: !showNetAssets,
            onTap: () => onChanged(false),
            scheme: scheme,
          ),
          _option(
            key: const Key('summary-net-assets'),
            label: '净资产',
            selected: showNetAssets,
            onTap: () => onChanged(true),
            scheme: scheme,
          ),
        ],
      ),
    );
  }

  Widget _option({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required ColorScheme scheme,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? scheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// 「N 项待更新」状态胶囊，只做提示，不再做方印。
class _StaleChip extends StatelessWidget {
  final int count;

  const _StaleChip({required this.count});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: scheme.tertiary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count 项待更新',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: scheme.onTertiaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
