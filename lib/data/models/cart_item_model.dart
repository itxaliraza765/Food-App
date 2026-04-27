// lib/data/models/cart_item_model.dart


class CartItemModel {
  final String productId;
  final String name;
  final String description;
  final double price;
  final String emoji;
  final String category;
  final double rating;
  int quantity;

  CartItemModel({
    required this.productId,
    required this.name,
    required this.description,
    required this.price,
    required this.emoji,
    required this.category,
    required this.rating,
    this.quantity = 1,
  });

  factory CartItemModel.fromMap(Map<String, dynamic> map) => CartItemModel(
    productId:   map['productId']   ?? '',
    name:        map['name']        ?? '',
    description: map['description'] ?? '',
    price:       (map['price']      ?? 0.0).toDouble(),
    emoji:       map['emoji']       ?? '🍽️',
    category:    map['category']    ?? '',
    rating:      (map['rating']     ?? 4.0).toDouble(),
    quantity:    map['quantity']    ?? 1,
  );

  Map<String, dynamic> toMap() => {
    'productId':   productId,
    'name':        name,
    'description': description,
    'price':       price,
    'emoji':       emoji,
    'category':    category,
    'rating':      rating,
    'quantity':    quantity,
  };

  double get total => price * quantity;
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
  String get formattedTotal => '\$${total.toStringAsFixed(2)}';
}