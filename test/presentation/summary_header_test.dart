import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_assets/domain/entities/portfolio_summary.dart';
import 'package:simple_assets/presentation/common/numeric_text.dart';
import 'package:simple_assets/presentation/overview/widgets/summary_header.dart';
import 'package:simple_assets/presentation/theme/app_theme.dart';
import 'package:simple_assets/presentation/theme/theme_presets.dart';
import 'package:simple_assets/presentation/theme/theme_texture.dart';

PortfolioSummary _summary() => PortfolioSummary(
      totalCost: Decimal.fromInt(1018000),
      totalInvested: Decimal.fromInt(1018000),
      totalMarketValue: Decimal.fromInt(1286430),
      totalAssets: Decimal.fromInt(1286430),
      netAssets: Decimal.fromInt(1220230),
      totalProfit: Decimal.fromInt(268430),
      totalReturnRate: 0.2637,
      allocations: const [],
    );

Widget _wrap(SummaryHeader header, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    themeAnimationDuration: Duration.zero,
    home: Scaffold(
      body: SingleChildScrollView(child: header),
    ),
  );
}

void main() {
  testWidgets('抬头带主题小景，待更新胶囊落在数字下方', (tester) async {
    await tester.pumpWidget(
      _wrap(SummaryHeader(summary: _summary(), staleCount: 3)),
    );

    expect(find.byType(ThemeVignette), findsOneWidget);
    expect(find.text('3 项待更新'), findsOneWidget);

    final number = tester.getTopLeft(find.byType(MoneyText).first);
    final chip = tester.getTopLeft(find.text('3 项待更新'));
    expect(chip.dy, greaterThan(number.dy));
  });

  testWidgets('大数字字距跟随主题的局部规则', (tester) async {
    for (final preset in AppThemePreset.values) {
      await tester.pumpWidget(
        _wrap(
          SummaryHeader(summary: _summary()),
          theme: AppTheme.lightFor(preset),
        ),
      );

      final text = tester.widget<Text>(
        find.descendant(
          of: find.byType(MoneyText).first,
          matching: find.byType(Text),
        ),
      );
      expect(text.style?.letterSpacing, preset.displayTracking);
    }
  });
}
