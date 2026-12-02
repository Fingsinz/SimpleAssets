import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_assets/presentation/theme/app_theme.dart';
import 'package:simple_assets/presentation/theme/theme_presets.dart';
import 'package:simple_assets/presentation/theme/theme_texture.dart';

void main() {
  testWidgets('六套主题都能绘制页面底纹与抬头小景', (tester) async {
    for (final preset in AppThemePreset.values) {
      for (final brightness in Brightness.values) {
        final theme = brightness == Brightness.light
            ? AppTheme.lightFor(preset)
            : AppTheme.darkFor(preset);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: Stack(
                children: [
                  Positioned.fill(child: ThemeBackdrop()),
                  Center(child: ThemeVignette()),
                ],
              ),
            ),
          ),
        );

        expect(find.byType(ThemeBackdrop), findsOneWidget);
        expect(find.byType(ThemeVignette), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });

  test('每套主题都有世界名、数字字距与底纹浓度', () {
    for (final preset in AppThemePreset.values) {
      expect(preset.worldName, isNotEmpty);
      expect(preset.displayTracking, lessThan(0));
      expect(
        preset.textureOpacity(Brightness.light),
        greaterThan(preset.textureOpacity(Brightness.dark)),
      );
    }
  });
}
