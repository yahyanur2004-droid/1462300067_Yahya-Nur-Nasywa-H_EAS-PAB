class Product {
  final int id;
  final String title;
  final String description;
  final double price;
  final String image;
  final String category;
  final int stock;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
    required this.stock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'] as Map<String, dynamic>?;
    int stock = rawRating != null
        ? (rawRating['count'] as num? ?? 10).toInt()
        : 10;
    stock = stock.clamp(2, 20);
    return Product(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      image: json['image'] as String,
      category: json['category'] as String,
      stock: stock,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'image': image,
      'category': category,
      'stock': stock,
    };
  }
}
