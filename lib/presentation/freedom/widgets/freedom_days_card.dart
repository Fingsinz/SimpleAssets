import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../../core/currency_formatter.dart';
import '../../../domain/entities/freedom_days.dart';
import '../../common/amount_visibility.dart';

/// 自由天数：纸面大数字 + 三档成本。
///
/// 有年化收益时按「资产 ÷（日成本 − 日被动收入）」估算；
/// 某档被动收入已覆盖成本时直接显示「已自由」。
class FreedomDaysCard extends StatelessWidget {
  final FreedomDaysSnapshot snapshot;
  final VoidCallback onEdit;

  const FreedomDaysCard({
    super.key,
    required this.snapshot,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final current = snapshot.entries.firstWhere(
      (entry) => entry.kind == FreedomCostKind.current,
      orElse: () => snapshot.entries.first,
    );
    final rate = snapshot.annualizedRate;
    final maxDays = snapshot.entries
        .where((entry) => entry.days != null)
        .fold<int>(0, (max, entry) => entry.days! > max ? entry.days! : max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '自由天数 · 当前生活',
          style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        _HeroValue(entry: current),
        const SizedBox(height: 7),
        _HeroNote(entry: current, rate: rate),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      '三档成本',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    TextButton(
                      key: const Key('freedom-edit-costs'),
                      onPressed: onEdit,
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        '编辑',
                        style: TextStyle(fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
                for (final entry in snapshot.entries) ...[
                  if (entry.kind != snapshot.entries.first.kind)
                    Divider(height: 1, color: scheme.outlineVariant),
                  _CostRow(
                    entry: entry,
                    maxDays: maxDays,
                    highlighted: entry.kind == FreedomCostKind.current,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroValue extends StatelessWidget {
  final FreedomDayEntry entry;

  const _HeroValue({required this.entry});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (entry.isFree) {
      return Text(
        '已自由',
        maxLines: 1,
        style: TextStyle(
          fontSize: 44,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.2,
          height: 1.02,
          color: scheme.primary,
        ),
      );
    }
    final days = entry.days;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              days == null
                  ? '—'
                  : CurrencyFormatter.quantity(Decimal.fromInt(days)),
              maxLines: 1,
              style: TextStyle(
                fontSize: 46,
                fontWeight: FontWeight.w700,
                letterSpacing: -1.6,
                height: 1,
                color: scheme.onSurface,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '天',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HeroNote extends StatelessWidget {
  final FreedomDayEntry entry;
  final double? rate;

  const _HeroNote({required this.entry, required this.rate});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final parts = <String>[];
    if (entry.isFree) {
      if (rate != null && rate! > 0) {
        parts.add('年化 ${rate!.toStringAsFixed(1)}%');
      }
    } else if (entry.years != null) {
      parts.add('约 ${entry.years!.toStringAsFixed(1)} 年');
      if (rate != null && rate! > 0) {
        parts.add('年化 ${rate!.toStringAsFixed(1)}%');
      }
    }
    if (parts.isEmpty) return const SizedBox.shrink();
    return Text(
      parts.join(' · '),
      style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
    );
  }
}

class _CostRow extends StatelessWidget {
  final FreedomDayEntry entry;
  final int maxDays;
  final bool highlighted;

  const _CostRow({
    required this.entry,
    required this.maxDays,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fraction = entry.isFree
        ? 1.0
        : maxDays <= 0 || entry.days == null
        ? 0.0
        : (entry.days! / maxDays).clamp(0.0, 1.0);
    final labelColor = highlighted ? scheme.primary : scheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.kind.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.monthlyCost == null
                      ? '未设置'
                      : '${context.money(entry.monthlyCost!)} / 月',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(3),
              ),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: fraction,
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 82,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                entry.isFree
                    ? '已自由'
                    : entry.days == null
                    ? '—'
                    : '${CurrencyFormatter.quantity(Decimal.fromInt(entry.days!))} 天',
                maxLines: 1,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
