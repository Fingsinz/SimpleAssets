import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/asset_holding.dart';
import '../common/app_actions_menu.dart';
import '../common/empty_state.dart';
import '../common/error_widget.dart';
import '../common/app_page.dart';
import '../common/category_mark.dart';
import '../common/numeric_text.dart';
import '../common/page_title.dart';
import '../common/profit_text.dart';
import '../common/skeleton.dart';
import '../providers/asset_providers.dart';
import '../providers/portfolio_providers.dart';
import '../providers/price_providers.dart';
import '../providers/settings_providers.dart';
import 'widgets/allocation_chart.dart';
import 'widgets/summary_header.dart';

class OverviewPage extends ConsumerWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdingsAsync = ref.watch(allHoldingsProvider);
    final summary = ref.watch(overviewSummaryProvider);
    final staleCount = ref.watch(stalePriceCountProvider);
    final hideAmounts = ref.watch(hideAmountsProvider);
    final refreshing = ref.watch(priceRefreshProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const PageTitle(title: '概览'),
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
              settingsActionEntry(context),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: holdingsAsync.when(
        loading: () => const OverviewSkeleton(),
        error: (error, stackTrace) => AppErrorWidget(
          message: '$error',
          onRetry: () => ref.invalidate(allHoldingsProvider),
        ),
        data: (holdings) {
          if (holdings.isEmpty) {
            return _buildEmpty(context);
          }
          final topHoldings = [...holdings]
            ..sort((a, b) => b.effectiveValue.compareTo(a.effectiveValue));
          return RefreshIndicator(
            onRefresh: () => _refresh(context, ref),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: AppPage(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SummaryHeader(
                            summary: summary,
                            staleCount: staleCount,
                          ),
                          const SizedBox(height: 24),
                          const _SectionTitle(title: '资产配置'),
                          const SizedBox(height: 10),
                          AllocationChart(allocations: summary.allocations),
                          if (topHoldings.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            const _SectionTitle(title: '持仓'),
                            const SizedBox(height: 10),
                            _HoldingsPreview(
                              holdings: topHoldings.take(3).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: AppPage(
              child: EmptyState(
                title: '还没有资产',
                message: '添加第一笔资产，开始记录你的资产配置与收益。',
                actionLabel: '添加第一笔资产',
                onAction: () => context.push('/holdings/add'),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final report = await ref.read(priceRefreshProvider.notifier).refreshAll();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(report.message)));
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    );
  }
}

/// 概览页的持仓预览：只取前 3 项，行内换行交给省略号。
class _HoldingsPreview extends StatelessWidget {
  final List<AssetHolding> holdings;

  const _HoldingsPreview({required this.holdings});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < holdings.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: scheme.outlineVariant),
            _HoldingPreviewRow(holding: holdings[i]),
          ],
        ],
      ),
    );
  }
}

class _HoldingPreviewRow extends StatelessWidget {
  final AssetHolding holding;

  const _HoldingPreviewRow({required this.holding});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final categoryLabel = holding.categoryName ?? holding.categoryId;
    final code = holding.code?.trim() ?? '';
    final meta = code.isEmpty ? categoryLabel : '$categoryLabel · $code';
    final showProfit =
        holding.isInvestment && (holding.isClosed || holding.hasValuation);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CategoryMark(
            categoryId: holding.categoryId,
            displayName: holding.categoryName,
            size: 38,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  holding.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: MoneyText(
                  value: holding.effectiveValue,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                  symbolScale: 0.76,
                ),
              ),
              if (showProfit) ...[
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: ProfitText(
                    amount: holding.profit,
                    percent: holding.returnRate,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
