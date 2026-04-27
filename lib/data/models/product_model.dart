import 'package:cloud_firestore/cloud_firestore.dart';
class ProductModel {
  final String id, name, description, category, imageUrl, emoji;
  final double price, rating;
  final bool available;
  const ProductModel({
    required this.id, required this.name, required this.description,
    required this.price, required this.category,
    this.imageUrl = '', this.emoji = '🍽️', this.rating = 4.0,
    this.available = true,
  });
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id, name: d['name'] ?? '', description: d['description'] ?? '',
      price: (d['price'] ?? 0.0).toDouble(), category: d['category'] ?? '',
      imageUrl: d['imageUrl'] ?? '', emoji: d['emoji'] ?? '🍽️',
      rating: (d['rating'] ?? 4.0).toDouble(), available: d['available'] ?? true,
    );
  }
  Map<String, dynamic> toFirestore() => {
    'name': name, 'description': description, 'price': price,
    'category': category, 'imageUrl': imageUrl, 'emoji': emoji,
    'rating': rating, 'available': available,
  };
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
}
