import 'package:decimal/decimal.dart';

import '../entities/freedom_days.dart';

/// 由资产、三档月成本与年化收益率计算自由天数（纯函数）。
///
/// 有可用的年化收益率时，天数按「资产 ÷（日成本 − 日被动收入）」估算；
/// 当某档的日被动收入已经覆盖日成本时，该档标记为已自由。
class BuildFreedomDays {
  const BuildFreedomDays();

  /// 超过这个年化（1000%）视为异常数据，不再据此估算。
  static const double maxPlausibleAnnualizedRate = 1000;

  FreedomDaysSnapshot call({
    required Decimal asset,
    required bool usesNetAssets,
    required Decimal? minimumMonthlyCost,
    required Decimal? currentMonthlyCost,
    required Decimal? idealMonthlyCost,
    required double? annualizedRate,
  }) => build(
    asset: asset,
    usesNetAssets: usesNetAssets,
    minimumMonthlyCost: minimumMonthlyCost,
    currentMonthlyCost: currentMonthlyCost,
    idealMonthlyCost: idealMonthlyCost,
    annualizedRate: annualizedRate,
  );

  static FreedomDaysSnapshot build({
    required Decimal asset,
    required bool usesNetAssets,
    required Decimal? minimumMonthlyCost,
    required Decimal? currentMonthlyCost,
    required Decimal? idealMonthlyCost,
    required double? annualizedRate,
  }) {
    final positiveAsset = asset > Decimal.zero ? asset : Decimal.zero;
    final usableRate =
        annualizedRate != null &&
            annualizedRate.isFinite &&
            annualizedRate.abs() <= maxPlausibleAnnualizedRate
        ? annualizedRate
        : null;

    FreedomDayEntry entry(FreedomCostKind kind, Decimal? cost) {
      final validCost = cost != null && cost > Decimal.zero ? cost : null;
      final outcome = _entry(positiveAsset, validCost, usableRate);
      return FreedomDayEntry(
        kind: kind,
        monthlyCost: validCost,
        days: outcome.days,
        years: outcome.years,
        isFree: outcome.isFree,
      );
    }

    final entries = <FreedomDayEntry>[
      entry(FreedomCostKind.minimum, minimumMonthlyCost),
      entry(FreedomCostKind.current, currentMonthlyCost),
      entry(FreedomCostKind.ideal, idealMonthlyCost),
    ];

    final currentCost = entries[FreedomCostKind.current.index].monthlyCost;

    FreedomCoverageState state;
    Decimal? monthlyPassiveIncome;
    double? coverage;

    if (positiveAsset == Decimal.zero) {
      state = FreedomCoverageState.noAssets;
    } else if (currentCost == null) {
      state = FreedomCoverageState.noCurrentCost;
    } else if (annualizedRate == null) {
      state = FreedomCoverageState.noAnnualizedRate;
    } else if (!annualizedRate.isFinite ||
        annualizedRate.abs() > maxPlausibleAnnualizedRate) {
      state = FreedomCoverageState.implausibleAnnualizedRate;
    } else if (annualizedRate <= 0) {
      state = FreedomCoverageState.negativeAnnualizedRate;
    } else {
      final rate = Decimal.parse(annualizedRate.toString());
      monthlyPassiveIncome = (positiveAsset * rate / Decimal.fromInt(1200))
          .toDecimal(scaleOnInfinitePrecision: 20);
      coverage = (monthlyPassiveIncome / currentCost).toDouble() * 100;
      state = FreedomCoverageState.available;
    }

    return FreedomDaysSnapshot(
      asset: positiveAsset,
      usesNetAssets: usesNetAssets,
      entries: [
        for (final item in entries)
          item.kind == FreedomCostKind.current
              ? FreedomDayEntry(
                  kind: item.kind,
                  monthlyCost: item.monthlyCost,
                  days: item.days,
                  years: item.years,
                  coverage: coverage,
                  isFree: item.isFree,
                )
              : item,
      ],
      annualizedRate: annualizedRate,
      monthlyPassiveIncome: monthlyPassiveIncome,
      coverageState: state,
    );
  }

  static _DayOutcome _entry(
    Decimal asset,
    Decimal? monthlyCost,
    double? annualizedRate,
  ) {
    if (asset <= Decimal.zero || monthlyCost == null) {
      return const _DayOutcome(days: null, years: null, isFree: false);
    }
    if (annualizedRate == null) {
      final days = _days(asset, monthlyCost);
      return _DayOutcome(
        days: days,
        years: days == null ? null : days / 365,
        isFree: false,
      );
    }

    final rate = Decimal.parse(annualizedRate.toString());
    final dailyPassive =
        (asset * rate / Decimal.fromInt(36500)).toDecimal(
          scaleOnInfinitePrecision: 20,
        );
    final dailyCost =
        (monthlyCost * Decimal.fromInt(12) / Decimal.fromInt(365)).toDecimal(
          scaleOnInfinitePrecision: 20,
        );

    if (dailyPassive >= dailyCost) {
      return const _DayOutcome(days: null, years: null, isFree: true);
    }

    final netBurn = dailyCost - dailyPassive;
    final rawDays = (asset / netBurn).toDecimal(
      scaleOnInfinitePrecision: 20,
    );
    final days = rawDays.toBigInt().toInt();
    return _DayOutcome(days: days, years: days / 365, isFree: false);
  }

  static int? _days(Decimal asset, Decimal monthlyCost) {
    if (asset <= Decimal.zero) return null;
    final days = (asset * Decimal.fromInt(365) /
            (monthlyCost * Decimal.fromInt(12)))
        .toDecimal(scaleOnInfinitePrecision: 20);
    return days.toBigInt().toInt();
  }
}

class _DayOutcome {
  final int? days;
  final double? years;
  final bool isFree;

  const _DayOutcome({
    required this.days,
    required this.years,
    required this.isFree,
  });
}
