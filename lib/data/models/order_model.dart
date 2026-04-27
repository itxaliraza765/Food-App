// lib/data/models/order_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItemModel {
  final String productId;
  final String name;
  final String emoji;
  final double price;
  final int quantity;

  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.emoji,
    required this.price,
    required this.quantity,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) => OrderItemModel(
    productId: map['productId'] ?? '',
    name:      map['name']      ?? '',
    emoji:     map['emoji']     ?? '🍽️',
    price:     (map['price']    ?? 0.0).toDouble(),
    quantity:  map['quantity']  ?? 1,
  );

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'name':      name,
    'emoji':     emoji,
    'price':     price,
    'quantity':  quantity,
  };

  double get total => price * quantity;
}

class OrderModel {
  final String id;
  final String userId;
  final List<OrderItemModel> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String status; // pending, confirmed, preparing, delivering, delivered, cancelled
  final String address;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    this.deliveryFee = 2.99,
    required this.total,
    this.status = 'pending',
    required this.address,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id:          doc.id,
      userId:      data['userId']      ?? '',
      items:       (data['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItemModel.fromMap(e as Map<String, dynamic>))
          .toList(),
      subtotal:    (data['subtotal']   ?? 0.0).toDouble(),
      deliveryFee: (data['deliveryFee']?? 2.99).toDouble(),
      total:       (data['total']      ?? 0.0).toDouble(),
      status:      data['status']      ?? 'pending',
      address:     data['address']     ?? '',
      createdAt:   (data['createdAt']  as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt:   (data['updatedAt']  as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId':      userId,
    'items':       items.map((e) => e.toMap()).toList(),
    'subtotal':    subtotal,
    'deliveryFee': deliveryFee,
    'total':       total,
    'status':      status,
    'address':     address,
    'createdAt':   Timestamp.fromDate(createdAt),
    'updatedAt':   Timestamp.fromDate(updatedAt),
  };

  String get statusLabel {
    switch (status) {
      case 'pending':    return 'Pending';
      case 'confirmed':  return 'Confirmed';
      case 'preparing':  return 'Preparing';
      case 'delivering': return 'On the Way';
      case 'delivered':  return 'Delivered';
      case 'cancelled':  return 'Cancelled';
      default:           return status;
    }
  }
}