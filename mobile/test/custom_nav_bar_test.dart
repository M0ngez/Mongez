import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mongez/core/theme/app_colors.dart';
import 'package:mongez/core/theme/app_themes.dart';
import 'package:mongez/core/widgets/custom_nav_bar.dart';
import 'package:mongez/core/widgets/unread_badge.dart';

void main() {
  const items = [
    NavItem(label: 'Home', iconPath: 'assets/images/home icon.png'),
    NavItem(label: 'Favorites', iconPath: 'assets/images/saved icon.png'),
    NavItem(
      label: 'Requests',
      iconPath: 'assets/images/shopping-cart.png',
      badgeCount: 3,
      badgeSemanticsLabel: '3 unread requests',
    ),
    NavItem(label: 'Account', iconPath: 'assets/images/user icon.png'),
  ];

  Widget wrap(ThemeData theme, {ValueChanged<int>? onTap}) => MaterialApp(
    theme: theme,
    home: Scaffold(
      extendBody: true,
      body: const SizedBox.expand(),
      bottomNavigationBar: CustomNavBar(
        currentIndex: 0,
        onTap: onTap ?? (_) {},
        elements: items,
      ),
    ),
  );

  BoxDecoration navDecoration(WidgetTester tester) {
    final boxes = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(CustomNavBar),
        matching: find.byType(DecoratedBox),
      ),
    );
    final box = boxes.firstWhere(
      (b) =>
          b.decoration is BoxDecoration &&
          (b.decoration as BoxDecoration).color != null &&
          (b.decoration as BoxDecoration).boxShadow != null,
    );
    return box.decoration as BoxDecoration;
  }

  testWidgets('light mode uses the themed light surface, not navy', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(AppThemes.lightTheme));
    await tester.pumpAndSettle();

    expect(navDecoration(tester).color, AppColors.surface);
    // Every destination mounts a badge widget; only the one with a
    // non-zero count is visible after the compact retune.
    expect(
      find.byWidgetPredicate((w) => w is UnreadBadge && w.count > 0),
      findsOneWidget,
    );
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('dark mode keeps the Mongez deep navy surface', (tester) async {
    await tester.pumpWidget(wrap(AppThemes.darkTheme));
    await tester.pumpAndSettle();

    expect(navDecoration(tester).color, AppColors.surfaceDark);
    expect(
      find.byWidgetPredicate((w) => w is UnreadBadge && w.count > 0),
      findsOneWidget,
    );
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('bar height was reduced (compact, Telegram-like rhythm)', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(AppThemes.lightTheme));
    await tester.pumpAndSettle();

    // Pre-retune height was ~93px (16 gap + 77 pill). The compact build
    // must be clearly shorter while staying tall enough for icon+label.
    final height = tester.getSize(find.byType(CustomNavBar)).height;
    debugPrint('nav height=$height');
    expect(height, lessThan(68));
    expect(height, greaterThan(56));
  });

  testWidgets('tap reports the destination index (tabs preserved)', (
    tester,
  ) async {
    int? tapped;
    await tester.pumpWidget(
      wrap(AppThemes.lightTheme, onTap: (i) => tapped = i),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(tapped, 2);
  });
}
