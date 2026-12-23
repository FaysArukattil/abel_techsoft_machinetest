import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ProductPage {
  const ProductPage(this.products, this.total);
  final List<ProductModel> products;
  final int total;
}

class ProductService {
  ProductService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const pageSize = 20;

  Future<ProductPage> fetchProducts({int skip = 0}) async {
    final uri = Uri.https('dummyjson.com', '/products',
        {'limit': '$pageSize', 'skip': '$skip'});
    final response =
        await _client.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Request failed: ${response.statusCode}');
    }
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    return ProductPage(
      (body['products'] as List)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      body['total'] as int,
    );
  }
}
