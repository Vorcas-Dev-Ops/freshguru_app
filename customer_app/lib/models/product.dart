class Product {
  final String id;
  final String name;
  final String? categoryId;
  final double price;
  final int stockAvailable;
  final int minOrderQty;
  final String? imageUrl;
  final List<dynamic>? categories;

  Product({
    required this.id,
    required this.name,
    this.categoryId,
    required this.price,
    required this.stockAvailable,
    required this.minOrderQty,
    this.imageUrl,
    this.categories,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'] ?? json['product_name'],
      categoryId: json['category_id'],
      price: double.parse(json['price']?.toString() ?? '0.0'),
      stockAvailable: json['stock_available'] ?? 0,
      minOrderQty: json['min_order_qty'] ?? 1,
      imageUrl: json['product_image'] ?? json['imageUrl'],
      categories: json['categories'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category_id': categoryId,
      'price': price,
      'stock_available': stockAvailable,
      'min_order_qty': minOrderQty,
      'product_image': imageUrl,
      'categories': categories,
    };
  }
}
