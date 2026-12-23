import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:product_explorer/main.dart';
import 'package:product_explorer/views/product_list_view.dart';
import 'package:product_explorer/views/splash_view.dart';
import 'package:product_explorer/widgets/product_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('splash screen transitions to product listing', (tester) async {
    final controller = controllerWith((_) async => page([1]));
    await controller.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const ProductExplorerApp(
          home: SplashView(duration: Duration(milliseconds: 200)),
        ),
      ),
    );

    expect(find.text('PRODUCT EXPLORER'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.text('Item 1'), findsOneWidget);
  });

  testWidgets('retry recovers, search filters, and detail push/pop works',
      (tester) async {
    var fail = true;
    final controller = controllerWith(
      (_) async => fail ? http.Response('', 500) : page([1, 2]),
    );
    await controller.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const ProductExplorerApp(home: ProductListView()),
      ),
    );
    expect(find.text('Retry'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 2'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Item 2');
    await tester.pumpAndSettle();
    expect(find.text('Item 1'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ProductCard),
        matching: find.text('Item 2'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byType(ProductCard).first);
    await tester.pumpAndSettle();
    expect(find.text('Product details'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Product Explorer'), findsOneWidget);
  });

  testWidgets('renders cleanly on small phone and landscape without overflow',
      (tester) async {
    final controller = controllerWith((_) async => page([1, 2, 3]));
    await controller.load();

    // Small phone (320x568)
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const ProductExplorerApp(home: ProductListView()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsNWidgets(3));

    // Landscape (800x400)
    tester.view.physicalSize = const Size(800, 400);
    await tester.pumpAndSettle();
    expect(find.byType(ProductCard), findsNWidgets(3));

    await tester.tap(find.byType(ProductCard).first);
    await tester.pumpAndSettle();
    expect(find.text('Product details'), findsOneWidget);
  });
}
