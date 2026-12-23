import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:product_explorer/controllers/product_controller.dart';
import 'package:product_explorer/services/cache_service.dart';
import 'package:product_explorer/services/product_service.dart';

http.Response page(List<int> ids, {int? total}) => http.Response(
      jsonEncode({
        'products': [
          for (final id in ids)
            {'id': id, 'title': 'Item $id', 'price': 10, 'rating': 4.5}
        ],
        'total': total ?? ids.length,
      }),
      200,
    );

ProductController controllerWith(
        Future<http.Response> Function(http.Request) handler) =>
    ProductController(
        ProductService(client: MockClient(handler)), CacheService());
