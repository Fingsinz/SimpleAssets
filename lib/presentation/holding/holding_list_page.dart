import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/asset_category.dart';
import '../../domain/entities/asset_holding.dart';
import '../common/app_actions_menu.dart';
import '../common/error_widget.dart';
import '../common/numeric_text.dart';
import '../common/page_title.dart';
import '../common/skeleton.dart';
import '../providers/asset_providers.dart';
import '../providers/price_providers.dart';
import '../providers/settings_providers.dart';
import 'widgets/category_card_pack.dart';

/// 资产页：八个品类对应八个卡包，点卡包进入该类别的卡组。
class HoldingListPage extends ConsumerWidget {
  const HoldingListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdingsAsync = ref.watch(allHoldingsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final categories = AssetCategoryOrder.sortCategories(
      categoriesAsync.valueOrNull ?? AssetCategory.builtIn,
    );
    final showClosed = ref.watch(showClosedHoldingsProvider);
    final hideAmounts = ref.watch(hideAmountsProvider);
    final refreshing = ref.watch(priceRefreshProvider).isLoading;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        toolbarHeight: 64,
        title: const PageTitle(title: '资产'),
        actions: [
          AppActionsMenu(
            entries: [
              AppActionEntry(
                itemKey: const Key('toggle-amounts'),
                label: hideAmounts ? '显示金额' : '隐藏金额',
                onTap: () => ref
                    .read(settingsProvider.notifier)
                    .setHideAmounts(!hideAmounts),
              ),
              AppActionEntry(
                itemKey: const Key('refresh-prices'),
                label: '刷新价格',
                enabled: !refreshing,
                onTap: () => _refresh(context, ref),
              ),
              AppActionEntry(
                itemKey: const Key('holdings-show-closed'),
                label: showClosed ? '隐藏已清仓资产' : '显示已清仓资产',
                onTap: () =>
                    ref.read(showClosedHoldingsProvider.notifier).state =
                        !showClosed,
              ),
              AppActionEntry(
                itemKey: const Key('open-transactions'),
                label: '全部流水',
                onTap: () => context.push('/transactions'),
              ),
              settingsActionEntry(context),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: holdingsAsync.when(
        loading: () => const HoldingsSkeleton(),
        error: (error, stackTrace) => AppErrorWidget(
          message: '$error',
          onRetry: () => ref.invalidate(allHoldingsProvider),
        ),
        data: (allHoldings) {
          final visible = showClosed
              ? allHoldings
              : allHoldings.where((item) => !item.isClosed).toList();
          final grouped = <String, List<AssetHolding>>{
            for (final category in categories) category.id: <AssetHolding>[],
          };
          for (final holding in visible) {
            grouped.putIfAbsent(holding.categoryId, () => []).add(holding);
          }
          for (final assets in grouped.values) {
            assets.sort((a, b) => b.effectiveValue.compareTo(a.effectiveValue));
          }
          final total = visible.fold(
            Decimal.zero,
            (sum, item) => sum + item.effectiveValue,
          );

          return RefreshIndicator(
            onRefresh: () => _refresh(context, ref),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: _SummaryRow(
                      packCount: categories.length,
                      cardCount: visible.length,
                      total: total,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 196,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final category = categories[index];
                      final assets =
                          grouped[category.id] ?? const <AssetHolding>[];
                      return CategoryCardPack(
                        key: ValueKey('category-pack-${category.id}'),
                        category: category,
                        holdings: assets,
                        onTap: () => context.push(
                          '/holdings/category/'
                          '${Uri.encodeComponent(category.id)}',
                        ),
                      );
                    }, childCount: categories.length),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final report = await ref.read(priceRefreshProvider.notifier).refreshAll();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(report.message)));
  }
}

class _SummaryRow extends StatelessWidget {
  final int packCount;
  final int cardCount;
  final Decimal total;

  const _SummaryRow({
    required this.packCount,
    required this.cardCount,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Text(
          '$packCount 个卡包 · $cardCount 张卡',
          style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
        ),
        const Spacer(),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '资产总额 ',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                MoneyText(
                  value: total,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  symbolScale: 0.72,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
