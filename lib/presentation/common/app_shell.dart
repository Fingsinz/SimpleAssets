import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/asset_providers.dart';
import '../providers/price_providers.dart';
import '../providers/settings_providers.dart';
import 'lazy_branch.dart';

class AppShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with SingleTickerProviderStateMixin {
  bool _autoRefreshTriggered = false;

  /// 切换底部 tab 时盖一层纸色再淡出，做出 120ms 的 fade-through。
  late final AnimationController _tabFade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 120),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAutoRefresh());
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationShell.currentIndex !=
        widget.navigationShell.currentIndex) {
      _tabFade.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _tabFade.dispose();
    super.dispose();
  }

  Future<void> _maybeAutoRefresh() async {
    if (_autoRefreshTriggered) return;
    _autoRefreshTriggered = true;
    try {
      final settings = await ref.read(settingsProvider.future);
      if (!settings.autoRefresh) return;
      final holdings = await ref.read(allHoldingsProvider.future);
      if (holdings.isEmpty) return;
      await ref.read(priceRefreshProvider.notifier).refreshAll(silent: true);
    } catch (_) {
      // 启动时自动刷新失败不打扰用户，可手动刷新。
    }
  }

  @override
  Widget build(BuildContext context) {
    final branchIndex = widget.navigationShell.currentIndex;
    final selectedIndex = branchIndex >= 2 ? branchIndex + 1 : branchIndex;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBuilder(
        animation: _tabFade,
        child: ShellBranchScope(
          index: branchIndex,
          child: widget.navigationShell,
        ),
        builder: (context, child) {
          final t = Curves.easeOut.transform(_tabFade.value);
          return Stack(
            children: [
              child!,
              if (t < 1)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(
                      color: Theme.of(context).scaffoldBackgroundColor
                          .withValues(alpha: 1 - t),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('nav-add'),
        onPressed: _showAddSheet,
        tooltip: '添加',
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 6,
        highlightElevation: 8,
        shape: CircleBorder(
          side: BorderSide(
            color: Theme.of(context).colorScheme.surface,
            width: 4,
          ),
        ),
        child: const Icon(Icons.add_rounded, size: 26),
      ),
      floatingActionButtonLocation: const _DockedAddFabLocation(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          if (index == 2) {
            _showAddSheet();
            return;
          }
          final branch = index < 2 ? index : index - 1;
          widget.navigationShell.goBranch(
            branch,
            initialLocation: branch == widget.navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: '概览',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded),
            label: '资产',
          ),
          NavigationDestination(icon: SizedBox.shrink(), label: ''),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: '统计',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: '自由',
          ),
        ],
      ),
    );
  }

  Future<void> _showAddSheet() async {
    final holdings = ref.read(allHoldingsProvider).valueOrNull ?? const [];
    final canRecord = holdings.any((holding) => holding.isPriceBased);

    final action = await showModalBottomSheet<_AddAction>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('add-asset-action'),
              leading: const Icon(Icons.add_circle_outline_rounded),
              title: const Text('添加资产'),
              onTap: () => Navigator.of(sheetContext).pop(_AddAction.asset),
            ),
            ListTile(
              key: const Key('add-transaction-action'),
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('记录交易'),
              subtitle: canRecord ? null : const Text('先添加一笔资产'),
              enabled: canRecord,
              onTap: canRecord
                  ? () => Navigator.of(sheetContext).pop(_AddAction.transaction)
                  : null,
            ),
          ],
        ),
      ),
    );

    if (!mounted || action == null) return;
    switch (action) {
      case _AddAction.asset:
        context.push('/holdings/add');
        break;
      case _AddAction.transaction:
        context.push('/transactions/new');
        break;
    }
  }
}

enum _AddAction { asset, transaction }

/// 把添加圆钮压回导航栏：顶边只高出栏顶 6px。
///
/// 标准 centerDocked 的圆心对齐栏顶，圆钮有一半露在内容区；
/// 这里下移一圈，让主操作仍在栏内，不再顶到内容。
class _DockedAddFabLocation extends StandardFabLocation with FabCenterOffsetX {
  const _DockedAddFabLocation();

  @override
  double getOffsetY(
    ScaffoldPrelayoutGeometry scaffoldGeometry,
    double adjustment,
  ) {
    return scaffoldGeometry.contentBottom - 6 + adjustment;
  }
}
