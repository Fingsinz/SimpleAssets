import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/asset_category.dart';
import '../../domain/entities/asset_holding.dart';
import '../common/empty_state.dart';
import '../common/error_widget.dart';
import '../common/loading_widget.dart';
import '../providers/asset_providers.dart';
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
          final assets =
              list
                  .where(
                    (item) =>
                        item.categoryId == categoryId &&
                        (showClosed || !item.isClosed),
                  )
                  .toList()
                ..sort((a, b) => b.effectiveValue.compareTo(a.effectiveValue));
          if (assets.isEmpty) {
            return EmptyState(
              title: '${category.displayName}暂无资产',
              message: '添加一笔资产后，它会以银行卡的形式出现在这里。',
              actionLabel: '添加资产',
              onAction: () => context.push('/holdings/add'),
            );
          }
          return _CardDeck(assets: assets, category: category);
        },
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
  late final AnimationController _controller;
  Animation<double>? _animation;
  int _topIndex = 0;
  double _drag = 0;
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
  }

  @override
  void didUpdateWidget(covariant _CardDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldIds = oldWidget.assets.map((item) => item.id).join(',');
    final newIds = widget.assets.map((item) => item.id).join(',');
    if (oldIds != newIds) {
      _topIndex = 0;
      _drag = 0;
      _animation = null;
      _animating = false;
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _endDrag() {
    if (widget.assets.length < 2 || _drag.abs() < 80) {
      _animateTo(0, Curves.easeOutCubic, onDone: () {});
      return;
    }

    final direction = _drag.isNegative ? -1.0 : 1.0;
    final distance = MediaQuery.sizeOf(context).height + 240;
    _animateTo(
      direction * distance,
      Curves.easeInCubic,
      onDone: () {
        setState(() {
          _topIndex = (_topIndex + 1) % widget.assets.length;
          _drag = 0;
        });
      },
    );
  }

  void _animateTo(double target, Curve curve, {required VoidCallback onDone}) {
    _animating = true;
    _animation = Tween<double>(
      begin: _drag,
      end: target,
    ).animate(CurvedAnimation(parent: _controller, curve: curve));
    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() {
        _animation = null;
        _animating = false;
        _drag = 0;
      });
      _controller.reset();
      onDone();
    });
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.assets.length;
    if (n == 0) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth - 48).clamp(240.0, 340.0);
          final cardHeight = cardWidth / 1.58;
          final visible = n < 4 ? n : 4;
          final cards = <Widget>[];

          for (var i = visible - 1; i >= 0; i--) {
            final index = (_topIndex + i) % n;
            final holding = widget.assets[index];
            final isTop = i == 0;
            final dy = isTop ? (_animation?.value ?? _drag) : i * 14.0;
            final scale = 1 - i * 0.015;
            final angle = const [0.0, -0.052, 0.049, -0.024][i];

            Widget card = SizedBox(
              width: cardWidth,
              height: cardHeight,
              child: BankAssetCard(
                holding: holding,
                categoryName: widget.category.displayName,
                lifted: isTop && (_animating || _drag.abs() > 4),
                showValue: isTop,
              ),
            );
            card = Transform.translate(
              offset: Offset(0, dy),
              child: Transform.rotate(
                angle: angle + (isTop ? dy * 0.0004 : 0),
                child: Transform.scale(scale: scale, child: card),
              ),
            );

            if (isTop) {
              card = GestureDetector(
                key: const Key('deck-top-card'),
                onTap: _animating
                    ? null
                    : () => context.push('/holdings/${holding.id}'),
                onVerticalDragUpdate: _animating
                    ? null
                    : (details) {
                        setState(() {
                          _drag += details.delta.dy;
                        });
                      },
                onVerticalDragEnd: _animating ? null : (_) => _endDrag(),
                child: card,
              );
            }

            cards.add(
              Positioned(
                left: 0,
                top: 0,
                width: cardWidth,
                height: cardHeight,
                child: card,
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: cardWidth,
                    height: cardHeight + 64,
                    child: Stack(clipBehavior: Clip.none, children: cards),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 28),
                child: Text(
                  '${_topIndex + 1}/$n',
                  key: const Key('deck-counter'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
