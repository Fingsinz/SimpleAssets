import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/portfolio_summary.dart';
import '../../common/fade_on_change.dart';
import '../../common/numeric_text.dart';
import '../../theme/app_colors.dart';

/// 概览头部：纸面大数字、收益胶囊与三项指标条带。
///
/// 数字直接落在纸面；收益额与收益率收进一枚语义浅底胶囊，
/// 三项指标装进带竖发丝线的浅色条带，给抬头第二个视觉锚点。
class SummaryHeader extends StatefulWidget {
  final PortfolioSummary summary;
  final int staleCount;

  const SummaryHeader({super.key, required this.summary, this.staleCount = 0});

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
            if (widget.staleCount > 0) _StaleChip(count: widget.staleCount),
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
                fontSize: 46,
                fontWeight: FontWeight.w700,
                letterSpacing: -1.5,
                height: 1.02,
              ),
              symbolScale: 0.5,
              symbolOpacity: 0.7,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: _ProfitPill(
              profit: summary.totalProfit,
              rate: summary.totalReturnRate,
              color: profitColor,
            ),
          ),
        ),
        const SizedBox(height: 18),
        _MetricBand(summary: summary, profitColor: profitColor),
      ],
    );
  }
}

/// 累计收益胶囊：收益额与收益率共用一个语义色浅底，抬头不再只有文字。
class _ProfitPill extends StatelessWidget {
  final Decimal profit;
  final double rate;
  final Color color;

  const _ProfitPill({
    required this.profit,
    required this.rate,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '累计',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 7),
          MoneyText(
            value: profit,
            showSign: true,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            symbolScale: 0.8,
          ),
          Container(
            width: 1,
            height: 12,
            margin: const EdgeInsets.symmetric(horizontal: 7),
            color: color.withValues(alpha: 0.25),
          ),
          PercentText(
            value: rate,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// 三项指标条带：一格一指标，竖发丝线分隔，比裸排三列更有重量。
class _MetricBand extends StatelessWidget {
  final PortfolioSummary summary;
  final Color profitColor;

  const _MetricBand({required this.summary, required this.profitColor});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          _cell(
            context,
            label: '总投入',
            value: MoneyText(
              value: summary.totalInvested,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
              symbolScale: 0.74,
            ),
          ),
          _divider(scheme),
          _cell(
            context,
            label: '累计收益',
            value: MoneyText(
              value: summary.totalProfit,
              showSign: true,
              style: TextStyle(
                color: profitColor,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
              symbolScale: 0.74,
            ),
          ),
          _divider(scheme),
          _cell(
            context,
            label: '收益率',
            value: PercentText(
              value: summary.totalReturnRate,
              style: TextStyle(
                color: profitColor,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              style: TextStyle(fontSize: 10.5, color: scheme.onSurfaceVariant),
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

  Widget _divider(ColorScheme scheme) {
    return Container(width: 1, height: 28, color: scheme.outlineVariant);
  }
}

/// 总资产 / 净资产口径切换。
class _MetricToggle extends StatelessWidget {
  final bool showNetAssets;
  final ValueChanged<bool> onChanged;

  const _MetricToggle({required this.showNetAssets, required this.onChanged});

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
