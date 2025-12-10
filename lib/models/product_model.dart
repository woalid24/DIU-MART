import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
class ProductModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String sellerId;
  @HiveField(2)
  final String title;
  @HiveField(3)
  final double price;
  @HiveField(4)
  final String description;
  @HiveField(5)
  final String category;
  @HiveField(6)
  final List<String> imageUrls;
  @HiveField(7)
  final DateTime createdAt;
  @HiveField(8)
  final bool isSold;

  ProductModel({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.imageUrls,
    required this.createdAt,
    this.isSold = false,
  });

  // Helper to maintain legacy map support if needed, but primary is Hive
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sellerId': sellerId,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'imageUrls': imageUrls,
      'createdAt': createdAt.toIso8601String(),
      'isSold': isSold,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map, String id) {
    return ProductModel(
      id: id,
      sellerId: map['sellerId'] ?? '',
      title: map['title'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      createdAt: DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now(), // Handle String or Timestamp if needed loosely
      isSold: map['isSold'] ?? false,
    );
  }
}
