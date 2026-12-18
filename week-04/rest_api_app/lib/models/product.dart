// MGD401 Week 4 — Lesson 76 (JSON) + Lesson 78 (Model Class).
import 'dart:convert';

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    this.thumbnail = '',
  });

  final int id;
  final String title;
  final double price;
  final String thumbnail;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: (json['id'] as num).toInt(),
        title: json['title'] as String,
        price: (json['price'] as num).toDouble(),
        thumbnail:
            (json['thumbnail'] as String?) ?? (json['image'] as String?) ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'thumbnail': thumbnail,
      };
}

/// Parses a JSON array string (Lesson 76) into model objects (Lesson 78).
List<Product> parseProductList(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! List) {
    throw const FormatException('Expected a JSON array of products');
  }
  return decoded
      .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
}
