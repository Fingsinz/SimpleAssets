import 'package:flutter/material.dart';

import '../../../core/currency_formatter.dart';
import '../../../domain/entities/asset_holding.dart';
import '../../common/amount_visibility.dart';
import '../../common/category_mark.dart';
import '../../common/numeric_text.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

/// 银行卡比例的资产卡：品类名优先，资产名、代码、金额与盈亏依次退后。
///
/// 卡面颜色取自品类墨，压深到白字可读；卡片自带 3px 厚度边与两层投影，
/// 叠放时只靠位移、缩放与旋转区分前后。
class BankAssetCard extends StatelessWidget {
  final AssetHolding holding;
  final String categoryName;
  final bool lifted;

  /// 金额与 ASSET 的显隐：卡组里只有顶牌显示，换牌时随动画淡入。
  ///
  /// 用动画而不是布尔量，换牌收尾时金额不会在一帧内跳出来。
  final Animation<double> valueOpacity;

  const BankAssetCard({
    super.key,
    required this.holding,
    required this.categoryName,
    this.lifted = false,
    this.valueOpacity = const AlwaysStoppedAnimation<double>(1),
  });

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.categoryColor(context, holding.categoryId);
    final base = AppColors.whiteLegibleInk(ink);
    final bottom = Color.lerp(base, Colors.black, 0.14)!;
    final edge = Color.lerp(base, Colors.black, 0.36)!;
    final white = Colors.white.withValues(alpha: 0.96);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, bottom],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(color: edge, offset: const Offset(0, 3), blurRadius: 0),
          BoxShadow(
            color: Colors.black.withValues(alpha: lifted ? 0.34 : 0.24),
            offset: Offset(0, lifted ? 20 : 16),
            blurRadius: lifted ? 44 : 30,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: lifted ? 0.20 : 0.16),
            offset: const Offset(0, 5),
            blurRadius: 10,
          ),
        ],
      ),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.25,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(17, 16, 17, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const _CardChip(),
                  const SizedBox(width: 9),
                  Icon(
                    Icons.contactless,
                    size: 18,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                  const Spacer(),
                  CategoryMark(
                    categoryId: holding.categoryId,
                    size: 22,
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white.withValues(alpha: 0.82),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                categoryName,
                key: ValueKey('bank-card-category-${holding.id}'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      holding.name,
                      key: ValueKey('bank-card-asset-${holding.id}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ),
                  if (holding.isClosed) ...[
                    const SizedBox(width: 6),
                    const _ClosedPill(),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                _metaLine(holding),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: valueOpacity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: MoneyText(
                              value: holding.effectiveValue,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                              symbolScale: 0.68,
                              symbolOpacity: 0.72,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: _BankProfit(holding: holding),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'ASSET',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.62),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 金额型资产没有收益，价格型资产未更新现价时给出状态。
class _BankProfit extends StatelessWidget {
  final AssetHolding holding;

  const _BankProfit({required this.holding});

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.tabular(
      TextStyle(
        color: Colors.white.withValues(alpha: 0.86),
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
    if (!holding.isInvestment) {
      return Text('—', style: style.copyWith(color: Colors.white54));
    }
    if (!holding.isClosed && !holding.hasValuation) {
      return Text(
        '待更新现价',
        style: style.copyWith(color: Colors.white.withValues(alpha: 0.72)),
      );
    }

    final hidden = context.amountsHidden;
    final value = holding.profit.toDouble();
    final sign = value > 0 && !hidden ? '+' : '';
    final amount = context.money(holding.profit);
    final percent = CurrencyFormatter.percent(holding.returnRate);
    return Text(
      '$sign$amount ($percent)',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}

class _CardChip extends StatelessWidget {
  const _CardChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.30),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white.withValues(alpha: 0.40)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            color: Colors.white.withValues(alpha: 0.55),
          ),
          const SizedBox(height: 4),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            color: Colors.white.withValues(alpha: 0.55),
          ),
        ],
      ),
    );
  }
}

class _ClosedPill extends StatelessWidget {
  const _ClosedPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '已清仓',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: Colors.white.withValues(alpha: 0.82),
          height: 1.2,
        ),
      ),
    );
  }
}

String _metaLine(AssetHolding holding) {
  if (holding.isCashLike) return '最近记录 ${_shortDate(holding.updatedAt)}';
  if (holding.isCustom) return '最近更新 ${_shortDate(holding.updatedAt)}';
  final code = holding.code?.trim() ?? '';
  return code.isEmpty ? '—' : code;
}

String _shortDate(DateTime value) =>
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';
