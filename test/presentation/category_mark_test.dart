import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_assets/presentation/common/category_mark.dart';

Widget _wrap(Widget child) {
  return MaterialApp(home: Scaffold(body: Center(child: child)));
}

void main() {
  testWidgets('品类印记改为绘制图标，不再渲染单字', (tester) async {
    await tester.pumpWidget(_wrap(const CategoryMark(categoryId: 'fund')));

    expect(
      find.descendant(
        of: find.byType(CategoryMark),
        matching: find.byType(Text),
      ),
      findsNothing,
    );
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(CategoryMark),
        matching: find.byType(CustomPaint),
      ),
    );
    expect(paint.painter, isNotNull);
  });

  testWidgets('自建品类回落到「其他」图形', (tester) async {
    await tester.pumpWidget(
      _wrap(const CategoryMark(categoryId: 'family-trust', size: 48)),
    );

    expect(tester.getSize(find.byType(CategoryMark)), const Size(48, 48));
    expect(
      find.descendant(
        of: find.byType(CategoryMark),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
  });
}
