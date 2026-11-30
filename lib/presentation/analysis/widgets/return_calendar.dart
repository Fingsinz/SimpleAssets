import 'package:flutter/material.dart';

import '../../../core/currency_formatter.dart';
import '../../../domain/entities/performance.dart';
import '../../common/app_menu.dart';
import '../../theme/app_colors.dart';

/// 年 × 月收益年历，红涨绿跌；一次只展示所选年份。
///
/// 12 个月排成 4×3 的圆角色块，不再使用格线表格。
class ReturnCalendar extends StatefulWidget {
  final List<CalendarYearPerformance> calendar;
  final bool hasEstimatedMonths;
  final String? selectedKey;
  final ValueChanged<DateTime>? onMonthTap;
  final ValueChanged<int>? onYearTap;
  final ValueChanged<int>? onYearChanged;

  const ReturnCalendar({
    super.key,
    required this.calendar,
    this.hasEstimatedMonths = false,
    this.selectedKey,
    this.onMonthTap,
    this.onYearTap,
    this.onYearChanged,
  });

  @override
  State<ReturnCalendar> createState() => _ReturnCalendarState();
}

class _ReturnCalendarState extends State<ReturnCalendar> {
  int? _year;

  int? _latestYear() =>
      widget.calendar.isEmpty ? null : widget.calendar.last.year;

  @override
  void initState() {
    super.initState();
    _year = _latestYear();
  }

  @override
  void didUpdateWidget(covariant ReturnCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.calendar.isEmpty) {
      _year = null;
      return;
    }
    final exists = widget.calendar.any((item) => item.year == _year);
    if (!exists) _year = _latestYear();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.calendar.isEmpty || _year == null) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    final yearData = widget.calendar.firstWhere(
      (item) => item.year == _year,
      orElse: () => widget.calendar.last,
    );
    final tileHeight = (50 +
            (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0.0, 1.2) *
                36)
        .toDouble();
    final annualRate = yearData.annualReturnRate;
    final annualColor = annualRate == null
        ? scheme.onSurfaceVariant
        : AppColors.change(context, annualRate);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '收益年历',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                _YearSelector(
                  years: [
                    for (final item in widget.calendar.reversed) item.year,
                  ],
                  year: yearData.year,
                  onChanged: (value) {
                    if (value == _year) return;
                    setState(() => _year = value);
                    widget.onYearChanged?.call(value);
                  },
                ),
                const SizedBox(width: 8),
                InkWell(
                  key: Key('calendar-${yearData.year}-all'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => widget.onYearTap?.call(yearData.year),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 5,
                    ),
                    child: Text(
                      annualRate == null
                          ? '--'
                          : CurrencyFormatter.percent(annualRate, digits: 1),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: annualColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Column(
              key: const Key('calendar-grid'),
              children: [
                for (var row = 0; row < 3; row++) ...[
                  if (row > 0) const SizedBox(height: 6),
                  Row(
                    children: [
                      for (var column = 0; column < 4; column++) ...[
                        if (column > 0) const SizedBox(width: 6),
                        Expanded(
                          child: _MonthTile(
                            year: yearData.year,
                            month: row * 4 + column + 1,
                            rate: yearData.months[row * 4 + column].returnRate,
                            selected: widget.selectedKey ==
                                '${yearData.year}-'
                                    '${(row * 4 + column + 1).toString().padLeft(2, '0')}',
                            onTap: () => widget.onMonthTap?.call(
                              DateTime(yearData.year, row * 4 + column + 1),
                            ),
                            height: tileHeight,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthTile extends StatelessWidget {
  final int year;
  final int month;
  final double? rate;
  final bool selected;
  final VoidCallback onTap;
  final double height;

  const _MonthTile({
    required this.year,
    required this.month,
    required this.rate,
    required this.selected,
    required this.onTap,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasRate = rate != null;
    final isZero = hasRate && rate!.abs() < 0.0000001;
    final tone = !hasRate || isZero
        ? null
        : (rate! > 0 ? AppColors.gain(context) : AppColors.loss(context));
    final intensity = hasRate ? (rate!.abs().clamp(0.0, 10.0) / 10.0) : 0.0;

    final background = selected
        ? scheme.primary.withValues(alpha: 0.18)
        : tone != null
        ? tone.withValues(alpha: 0.10 + intensity * 0.12)
        : scheme.surfaceContainerHighest.withValues(alpha: 0.5);

    return InkWell(
      key: Key('calendar-$year-${month.toString().padLeft(2, '0')}'),
      borderRadius: BorderRadius.circular(12),
      onTap: hasRate ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          border: selected
              ? Border.all(color: scheme.primary, width: 1)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$month月',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: scheme.onSurfaceVariant,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                hasRate ? CurrencyFormatter.percent(rate!, digits: 1) : '—',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: hasRate ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YearSelector extends StatelessWidget {
  final List<int> years;
  final int year;
  final ValueChanged<int> onChanged;

  const _YearSelector({
    required this.years,
    required this.year,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppDropdown<int>(
      key: const Key('calendar-year-selector'),
      value: year,
      tooltip: '切换年份',
      menuWidth: 104,
      items: [
        for (final value in years)
          AppDropdownItem(value: value, label: '$value'),
      ],
      onChanged: onChanged,
    );
  }
}
