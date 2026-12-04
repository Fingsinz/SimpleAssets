import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/asset_category.dart';
import '../../domain/entities/asset_holding.dart';
import '../../domain/entities/portfolio_summary.dart';
import '../../domain/usecases/build_portfolio_summary.dart';
import '../common/empty_state.dart';
import '../common/error_widget.dart';
import '../common/loading_widget.dart';
import '../common/numeric_text.dart';
import '../providers/asset_providers.dart';
import '../theme/app_colors.dart';
import 'widgets/bank_asset_card.dart';

/// 品类卡组：把该品类的资产卡叠在一起，上下滑动循环刷卡。
class CategoryCardDeckPage extends ConsumerWidget {
  final String categoryId;

  const CategoryCardDeckPage({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdingsAsync = ref.watch(allHoldingsProvider);
    final categories =
        ref.watch(categoriesProvider).valueOrNull ?? AssetCategory.builtIn;
    final category = categories.firstWhere(
      (item) => item.id == categoryId,
      orElse: () =>
          AssetCategory.findBuiltIn(categoryId) ??
          AssetCategory(id: categoryId, displayName: categoryId),
    );
    final showClosed = ref.watch(showClosedHoldingsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(category.displayName),
        actions: const [SizedBox(width: 8)],
      ),
      body: holdingsAsync.when(
        loading: () => const LoadingWidget(),
        error: (error, stackTrace) => AppErrorWidget(
          message: '$error',
          onRetry: () => ref.invalidate(allHoldingsProvider),
        ),
        data: (list) {
          final visible = list
              .where((item) => showClosed || !item.isClosed)
              .toList();
          final assets =
              visible.where((item) => item.categoryId == categoryId).toList()
                ..sort((a, b) => b.effectiveValue.compareTo(a.effectiveValue));
          if (assets.isEmpty) {
            return EmptyState(
              title: '${category.displayName}暂无资产',
              message: '添加一笔资产后，它会以银行卡的形式出现在这里。',
              actionLabel: '添加资产',
              onAction: () => context.push('/holdings/add'),
            );
          }

          final summary = BuildPortfolioSummary.build(
            visible,
            includeAmountBasedInValue: true,
          );
          CategoryAllocation? allocation;
          for (final item in summary.allocations) {
            if (item.categoryId == categoryId) {
              allocation = item;
              break;
            }
          }
          final hasInvestments = assets.any((item) => item.isInvestment);

          return Column(
            children: [
              _DeckSummary(
                count: assets.length,
                total:
                    allocation?.marketValue ??
                    assets.fold(
                      Decimal.zero,
                      (sum, item) => sum + item.effectiveValue,
                    ),
                share: allocation?.percentage ?? 0,
                profit: hasInvestments
                    ? (allocation?.profit ?? Decimal.zero)
                    : null,
                returnRate: allocation?.returnRate,
              ),
              Expanded(
                child: _CardDeck(assets: assets, category: category),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 抬头：市值合计、累计收益与张数 / 占比，给卡组一个落点。
class _DeckSummary extends StatelessWidget {
  final int count;
  final Decimal total;
  final double share;
  final Decimal? profit;
  final double? returnRate;

  const _DeckSummary({
    required this.count,
    required this.total,
    required this.share,
    required this.profit,
    required this.returnRate,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final profitValue = profit?.toDouble() ?? 0;
    final profitColor = AppColors.change(context, profitValue);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '市值合计',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MoneyText(
                      value: total,
                      style: TextStyle(
                        fontSize: 33,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.9,
                        height: 1.05,
                        color: scheme.onSurface,
                      ),
                      symbolScale: 0.52,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$count 张卡',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      if (share > 0) ...[
                        const SizedBox(height: 3),
                        Text(
                          '占组合 ${share.round()}%',
                          style: TextStyle(
                            fontSize: 11,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (profit != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    '累计收益',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 6),
                  MoneyText(
                    value: profit!,
                    showSign: true,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: profitColor,
                    ),
                    symbolScale: 0.82,
                  ),
                  const SizedBox(width: 4),
                  PercentText(
                    value: returnRate,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: profitColor,
                    ),
                    percentScale: 0.86,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CardDeck extends StatefulWidget {
  final List<AssetHolding> assets;
  final AssetCategory category;

  const _CardDeck({required this.assets, required this.category});

  @override
  State<_CardDeck> createState() => _CardDeckState();
}

class _CardDeckState extends State<_CardDeck>
    with SingleTickerProviderStateMixin {
  static const _maxSlots = 4;
  static const _dyStep = 14.0;
  static const _scaleStep = 0.015;
  static const _tilts = <double>[0, -0.052, 0.049, -0.024];
  static const _flingThreshold = 70.0;

  late final AnimationController _controller;
  late final CurvedAnimation _settle;
  late final CurvedAnimation _incomingValue;

  /// 拖动位移单独放在 ValueNotifier 里：拖动时只重建变换，不重建卡面。
  final _drag = ValueNotifier<double>(0);

  int _topIndex = 0;
  bool _dragging = false;
  bool _animating = false;
  bool _flinging = false;
  double _releasedDrag = 0;
  double _flingSign = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _settle = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _incomingValue = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.38, 1, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(covariant _CardDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldIds = oldWidget.assets.map((item) => item.id).join(',');
    final newIds = widget.assets.map((item) => item.id).join(',');
    if (oldIds != newIds) {
      _topIndex = 0;
      _drag.value = 0;
      _dragging = false;
      _animating = false;
      _flinging = false;
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _settle.dispose();
    _incomingValue.dispose();
    _controller.dispose();
    _drag.dispose();
    super.dispose();
  }

  void _onDragStart(DragStartDetails details) {
    if (_animating) return;
    setState(() {
      _dragging = true;
      _drag.value = 0;
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_animating || !_dragging) return;
    _drag.value += details.delta.dy;
  }

  void _onDragEnd(DragEndDetails details) {
    if (_animating || !_dragging) return;
    setState(() => _dragging = false);
    final drag = _drag.value;
    if (widget.assets.length < 2 || drag.abs() < _flingThreshold) {
      _returnToRest(drag);
    } else {
      _flyOut(drag);
    }
  }

  void _onDragCancel() {
    if (_animating || !_dragging) return;
    setState(() => _dragging = false);
    _returnToRest(_drag.value);
  }

  void _returnToRest(double from) {
    _releasedDrag = from;
    setState(() {
      _animating = true;
      _flinging = false;
    });
    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() {
        _drag.value = 0;
        _animating = false;
      });
      _controller.reset();
    });
  }

  void _flyOut(double from) {
    _releasedDrag = from;
    _flingSign = from.isNegative ? -1 : 1;
    final n = widget.assets.length;
    setState(() {
      _animating = true;
      _flinging = true;
    });
    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      // 动画收尾时的位移与换牌后的静止姿态完全重合，换牌不会跳一下。
      setState(() {
        _topIndex = (_topIndex + 1) % n;
        _drag.value = 0;
        _animating = false;
        _flinging = false;
      });
      _controller.reset();
    });
  }

  ({double dy, double scale, double tilt}) _rest(int slot) => (
    dy: slot * _dyStep,
    scale: 1 - slot * _scaleStep,
    tilt: _tilts[slot % _tilts.length],
  );

  static double _lerp(double begin, double end, double t) =>
      begin + (end - begin) * t;

  static double _segment(double t, double begin, double end) =>
      ((t - begin) / (end - begin)).clamp(0.0, 1.0);

  Widget _buildSlotCard(int slot) {
    final index = (_topIndex + slot) % widget.assets.length;
    final isTop = slot == 0;
    final valueOpacity = isTop
        ? const AlwaysStoppedAnimation<double>(1)
        : (_flinging && slot == 1
              ? _incomingValue
              : const AlwaysStoppedAnimation<double>(0));
    return RepaintBoundary(
      child: BankAssetCard(
        holding: widget.assets[index],
        categoryName: widget.category.displayName,
        lifted: isTop && (_dragging || _animating),
        valueOpacity: valueOpacity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.assets.length;
    if (n == 0) return const SizedBox.shrink();

    final visible = math.min(n, _maxSlots);
    final slots = visible + (_flinging ? 1 : 0);
    final cards = List<Widget>.generate(slots, _buildSlotCard);

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 48).clamp(
                240.0,
                340.0,
              );
              final cardHeight = cardWidth / 1.58;
              final flyDistance = MediaQuery.sizeOf(context).height * 0.9;

              return Center(
                child: SizedBox(
                  width: cardWidth,
                  height: cardHeight + 64,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_controller, _drag]),
                    builder: (context, _) => _buildStack(
                      cards: cards,
                      visible: visible,
                      cardWidth: cardWidth,
                      cardHeight: cardHeight,
                      flyDistance: flyDistance,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        _buildFooter(context, n),
      ],
    );
  }

  Widget _buildStack({
    required List<Widget> cards,
    required int visible,
    required double cardWidth,
    required double cardHeight,
    required double flyDistance,
  }) {
    final progress = _animating ? _settle.value : 0.0;
    final children = <Widget>[];

    // 从最底层往上叠，slot 0 最后绘制，压在最上面。
    for (var slot = cards.length - 1; slot >= 0; slot--) {
      final rest = _rest(slot);
      var dx = 0.0;
      late double dy;
      var scale = rest.scale;
      var tilt = rest.tilt;
      var opacity = 1.0;

      if (slot == 0) {
        if (_flinging) {
          dy = _releasedDrag + _flingSign * flyDistance * progress;
          dx = _flingSign * 44 * progress;
          tilt = _releasedDrag * 0.0004 + _flingSign * 0.2 * progress;
          opacity = 1 - _segment(progress, 0.45, 1);
        } else if (_animating) {
          dy = _releasedDrag * (1 - progress);
          tilt = dy * 0.0004;
        } else {
          dy = _drag.value;
          tilt = dy * 0.0004;
        }
      } else if (_flinging) {
        // 补位：每张卡同时升到上一格，收尾时正好落在新卡组的静止位置。
        final previous = _rest(slot - 1);
        dy = _lerp(rest.dy, previous.dy, progress);
        scale = _lerp(rest.scale, previous.scale, progress);
        tilt = _lerp(rest.tilt, previous.tilt, progress);
        if (slot == visible) {
          opacity = _segment(progress, 0.4, 1);
        }
      } else {
        dy = rest.dy;
      }

      Widget card = Transform.translate(
        offset: Offset(dx, dy),
        child: Transform.rotate(
          angle: tilt,
          child: Transform.scale(scale: scale, child: cards[slot]),
        ),
      );
      if (opacity < 1) {
        card = Opacity(opacity: opacity, child: card);
      }
      if (slot == 0) {
        card = GestureDetector(
          key: const Key('deck-top-card'),
          onTap: _animating
              ? null
              : () => context.push('/holdings/${widget.assets[_topIndex].id}'),
          onVerticalDragStart: _onDragStart,
          onVerticalDragUpdate: _onDragUpdate,
          onVerticalDragEnd: _onDragEnd,
          onVerticalDragCancel: _onDragCancel,
          child: card,
        );
      }

      children.add(
        Positioned(
          key: ValueKey('deck-slot-$slot'),
          left: 0,
          top: 0,
          width: cardWidth,
          height: cardHeight,
          child: card,
        ),
      );
    }

    return Stack(clipBehavior: Clip.none, children: children);
  }

  Widget _buildFooter(BuildContext context, int n) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 0, 26, 24),
      child: Row(
        children: [
          Icon(
            Icons.unfold_more_rounded,
            size: 17,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _PositionRail(
              fraction: (_topIndex + 1) / n,
              color: AppColors.categoryColor(context, widget.category.id),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${_topIndex + 1}/$n',
            key: const Key('deck-counter'),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// 卡组位置比例尺：让人知道这一叠里翻到了第几张。
class _PositionRail extends StatelessWidget {
  final double fraction;
  final Color color;

  const _PositionRail({required this.fraction, required this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return SizedBox(
          height: 3,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                height: 3,
                width: (width * fraction).clamp(8.0, width),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
