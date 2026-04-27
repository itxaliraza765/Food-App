// lib/presentation/providers/product_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/product_model.dart';
import '../../data/models/order_model.dart';
import '../../data/models/cart_item_model.dart';
import '../../data/services/firestore_service.dart';
import 'auth_provider.dart' hide firestoreServiceProvider;
import 'cart_provider.dart';

// ── Products by Category ──────────────────────────────────────────────────────
final productsByCategoryProvider =
StreamProvider.family<List<ProductModel>, String>((ref, category) {
  return ref.watch(firestoreServiceProvider).productsStream(category);
});

// ── Search ────────────────────────────────────────────────────────────────────
final searchQueryProvider = StateProvider<String>((_) => '');

final searchResultsProvider =
FutureProvider.family<List<ProductModel>, String>((ref, query) async {
  if (query.isEmpty) return [];
  return ref.watch(firestoreServiceProvider).searchProducts(query);
});

// ── Orders ────────────────────────────────────────────────────────────────────
final ordersProvider = StreamProvider<List<OrderModel>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).ordersStream(user.uid);
});

// ── Place Order ───────────────────────────────────────────────────────────────
class OrderNotifier extends StateNotifier<AsyncValue<String?>> {
  final FirestoreService _firestore;
  final Ref _ref;

  OrderNotifier(this._firestore, this._ref)
      : super(const AsyncValue.data(null));

  Future<String?> placeOrder({
    required List<CartItemModel> items,
    required String address,
    required String userId,
  }) async {
    state = const AsyncValue.loading();
    try {
      final subtotal    = items.fold(0.0, (s, i) => s + i.total);
      const deliveryFee = 2.99;
      final total       = subtotal + deliveryFee;

      final order = OrderModel(
        id:          '',
        userId:      userId,
        items:       items.map((i) => OrderItemModel(
          productId: i.productId,
          name:      i.name,
          emoji:     i.emoji,
          price:     i.price,
          quantity:  i.quantity,
        )).toList(),
        subtotal:    subtotal,
        deliveryFee: deliveryFee,
        total:       total,
        address:     address,
        createdAt:   DateTime.now(),
        updatedAt:   DateTime.now(),
      );

      final orderId = await _firestore.placeOrder(order);
      await _ref.read(cartProvider.notifier).clear();
      state = AsyncValue.data(orderId);
      return orderId;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }
}

final orderNotifierProvider =
StateNotifierProvider<OrderNotifier, AsyncValue<String?>>((ref) {
  return OrderNotifier(
    ref.watch(firestoreServiceProvider),
    ref,
  );
});