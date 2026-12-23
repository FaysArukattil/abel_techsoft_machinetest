class ProductModel {
  ProductModel.fromJson(this.json);

  /// Raw API map, kept so the offline cache stores exactly what was fetched.
  final Map<String, dynamic> json;

  int get id => json['id'] as int;
  String get title => _text('title');
  String get description => _text('description');
  String get category => _text('category');
  String get brand => _text('brand');
  String get thumbnail => _text('thumbnail');
  double get price => _number('price');
  double get discount => _number('discountPercentage');
  double get rating => _number('rating');
  int get stock => _number('stock').toInt();
  List<String> get images => (json['images'] as List? ?? []).cast<String>();

  /// Optional extra fields; missing ones are left out.
  Map<String, String> get details => {
        'Availability': _text('availabilityStatus'),
        'Warranty': _text('warrantyInformation'),
        'Shipping': _text('shippingInformation'),
        'Returns': _text('returnPolicy'),
        'Minimum order': _text('minimumOrderQuantity'),
        'SKU': _text('sku'),
      }..removeWhere((_, value) => value.isEmpty);

  String _text(String key) => json[key]?.toString() ?? '';
  double _number(String key) => (json[key] as num?)?.toDouble() ?? 0;
}
