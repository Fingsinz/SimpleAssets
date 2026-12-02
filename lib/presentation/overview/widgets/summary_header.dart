import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/portfolio_summary.dart';
import '../../common/fade_on_change.dart';
import '../../common/numeric_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/theme_presets.dart';
import '../../theme/theme_texture.dart';

/// 概览头部：一张纸卡，大数字、累计收益率与本金/收益比例尺。
///
/// 数字直接落在纸卡上；金额过长时整体等比缩放，始终单行。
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
    final preset =
        Theme.of(context).extension<AppPalette>()?.preset ??
        AppThemePreset.indigo;
    final headline = _showNetAssets ? summary.netAssets : summary.totalAssets;
    final profitColor = AppColors.change(
      context,
      summary.totalProfit.toDouble(),
    );
    final accentRule = preset == AppThemePreset.gilt ||
            preset == AppThemePreset.sunset
        ? scheme.primary.withValues(alpha: 0.22)
        : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.72],
            colors: [
              scheme.primary.withValues(alpha: 0.05),
              scheme.surface.withValues(alpha: 0),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                18,
                18,
                accentRule == null ? 16 : 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MetricToggle(
                        showNetAssets: _showNetAssets,
                        onChanged: (value) =>
                            setState(() => _showNetAssets = value),
                      ),
                      const Spacer(),
                      const ThemeVignette(),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FadeOnChange(
                    valueKey: headline,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      // 金额过长时整体缩放，保持一行。
                      child: MoneyText(
                        value: headline,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 50,
                          fontWeight: FontWeight.w700,
                          letterSpacing: preset.displayTracking,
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
                      child: _RateLine(
                        rate: summary.totalReturnRate,
                        color: profitColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 17),
                  _CompositionBar(
                    summary: summary,
                    profitColor: profitColor,
                    staleCount: widget.staleCount,
                  ),
                ],
              ),
            ),
            if (accentRule != null) Container(height: 1, color: accentRule),
          ],
        ),
      ),
    );
  }
}

/// 累计收益率：一行字，不再用一个胶囊把它包起来。
class _RateLine extends StatelessWidget {
  final double rate;
  final Color color;

  const _RateLine({required this.rate, required this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '累计收益率',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 7),
        PercentText(
          value: rate,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// 本金 / 收益比例尺：两端各带金额与占比，是抬头唯一的数据图形。
class _CompositionBar extends StatelessWidget {
  final PortfolioSummary summary;
  final Color profitColor;
  final int staleCount;

  const _CompositionBar({
    required this.summary,
    required this.profitColor,
    this.staleCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final invested = summary.totalInvested;
    final profit = summary.totalProfit;
    final baseValue = (invested + profit).toDouble();
    if (baseValue <= 0) return const SizedBox.shrink();

    final investedValue = invested.toDouble();
    final profitValue = profit.toDouble();
    final hasProfit = profitValue > 0;
    final principalShare = hasProfit
        ? (investedValue / baseValue).clamp(0.0, 1.0)
        : 1.0;
    final profitShare = hasProfit
        ? (profitValue / baseValue).clamp(0.0, 1.0)
        : 0.0;
    final principalColor = scheme.outline.withValues(alpha: 0.55);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (!hasProfit) {
              return _segment(width, principalColor);
            }
            const gap = 2.0;
            final usable = width - gap;
            return Row(
              children: [
                _segment(usable * principalShare, principalColor),
                const SizedBox(width: gap),
                _segment(usable * profitShare, profitColor),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _CompLabel(
                  label: '总投入',
                  amount: invested,
                  color: scheme.onSurface,
                  share: hasProfit ? principalShare : null,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: _CompLabel(
                  label: '累计收益',
                  amount: profit,
                  color: profitColor,
                  showSign: true,
                  share: hasProfit ? profitShare : null,
                ),
              ),
            ),
            if (staleCount > 0) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: _StaleChip(count: staleCount),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _segment(double width, Color color) {
    return SizedBox(
      width: width,
      height: 10,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _CompLabel extends StatelessWidget {
  final String label;
  final Decimal amount;
  final Color color;
  final bool showSign;
  final double? share;

  const _CompLabel({
    required this.label,
    required this.amount,
    required this.color,
    this.showSign = false,
    this.share,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final percent = share == null ? null : (share! * 100).round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 4),
        MoneyText(
          value: amount,
          showSign: showSign,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
          symbolScale: 0.82,
        ),
        if (percent != null) ...[
          const SizedBox(width: 4),
          Text(
            '· $percent%',
            style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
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
