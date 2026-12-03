import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../analysis/analysis_page.dart';
import '../common/app_shell.dart';
import '../common/lazy_branch.dart';
import '../freedom/freedom_page.dart';
import '../holding/add_holding_page.dart';
import '../holding/category_card_deck_page.dart';
import '../holding/holding_detail_page.dart';
import '../holding/holding_list_page.dart';
import '../holding/monthly_price_page.dart';
import '../overview/overview_page.dart';
import '../settings/privacy_page.dart';
import '../settings/settings_page.dart';
import '../settings/technical_page.dart';
import '../transaction/transaction_form_page.dart';
import '../transaction/transaction_list_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/overview',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/overview',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: OverviewPage()),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/holdings',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: LazyBranch(index: 1, child: HoldingListPage()),
              ),
              routes: [
                GoRoute(
                  path: 'add',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => const AddHoldingPage(),
                ),
                GoRoute(
                  path: 'category/:categoryId',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => CategoryCardDeckPage(
                    categoryId: state.pathParameters['categoryId'] ?? '',
                  ),
                ),
                GoRoute(
                  path: ':id',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) {
                    final id = int.tryParse(state.pathParameters['id'] ?? '');
                    if (id == null) {
                      return const _NotFoundPage();
                    }
                    return HoldingDetailPage(holdingId: id);
                  },
                  routes: [
                    GoRoute(
                      path: 'edit',
                      parentNavigatorKey: _rootNavigatorKey,
                      builder: (context, state) {
                        final id = int.tryParse(
                          state.pathParameters['id'] ?? '',
                        );
                        if (id == null) {
                          return const _NotFoundPage();
                        }
                        return AddHoldingPage(holdingId: id);
                      },
                    ),
                    GoRoute(
                      path: 'prices',
                      parentNavigatorKey: _rootNavigatorKey,
                      builder: (context, state) {
                        final id = int.tryParse(
                          state.pathParameters['id'] ?? '',
                        );
                        if (id == null) {
                          return const _NotFoundPage();
                        }
                        return MonthlyPricePage(holdingId: id);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/analysis',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: LazyBranch(index: 2, child: AnalysisPage()),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/freedom',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: LazyBranch(index: 3, child: FreedomPage()),
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
      routes: [
        GoRoute(
          path: 'technical',
          builder: (context, state) => const TechnicalPage(),
        ),
        GoRoute(
          path: 'privacy',
          builder: (context, state) => const PrivacyPage(),
        ),
      ],
    ),
    GoRoute(
      path: '/transactions',
      builder: (context, state) => const TransactionListPage(),
    ),
    GoRoute(
      path: '/transactions/new',
      builder: (context, state) => TransactionFormPage(
        holdingId: int.tryParse(state.uri.queryParameters['holdingId'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/transactions/:id/edit',
      builder: (context, state) => TransactionFormPage(
        transactionId: int.tryParse(state.pathParameters['id'] ?? ''),
      ),
    ),
  ],
  errorBuilder: (context, state) =>
      _NotFoundPage(message: state.error?.toString()),
);

class _NotFoundPage extends StatelessWidget {
  final String? message;

  const _NotFoundPage({this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('页面不存在')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(message ?? '未找到该页面', textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
