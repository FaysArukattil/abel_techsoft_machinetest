import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:product_explorer/controllers/product_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('loads products', () async {
    final c = controllerWith((_) async => page([1, 2]));
    await c.load();
    expect(c.state, ViewState.success);
    expect(c.products.length, 2);
    expect(c.products.first.brand, isEmpty);
  });

  test('reports an empty catalogue', () async {
    final c = controllerWith((_) async => page([]));
    await c.load();
    expect(c.state, ViewState.empty);
  });

  test('reports an error when there is no cache', () async {
    final c = controllerWith((_) async => http.Response('', 500));
    await c.load();
    expect(c.state, ViewState.error);
  });

  test('falls back to cached products when offline', () async {
    await controllerWith((_) async => page([1])).load();
    final c = controllerWith((_) async => throw http.ClientException('down'));
    await c.load();
    expect(c.isOffline, isTrue);
    expect(c.products.single.title, 'Item 1');
  });

  test('appends the next page and recovers from a failed one', () async {
    var fail = true;
    final c = controllerWith((request) async {
      if (request.url.queryParameters['skip'] == '0') {
        return page([1], total: 2);
      }
      return fail ? http.Response('', 500) : page([2], total: 2);
    });
    await c.load();
    await c.loadMore();
    expect(c.loadMoreFailed, isTrue);
    fail = false;
    await c.loadMore();
    expect(c.products.map((p) => p.id), [1, 2]);
    expect(c.hasMore, isFalse);
  });

  test('filters products by search query and category', () async {
    final c = controllerWith((_) async => page([1, 2]));
    await c.load();

    c.setSearchQuery('Item 2');
    expect(c.filteredProducts.map((p) => p.id), [2]);

    c.clearFilters();
    expect(c.filteredProducts.length, 2);
  });
}
