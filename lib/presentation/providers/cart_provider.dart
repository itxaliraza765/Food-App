// lib/presentation/providers/cart_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/cart_item_model.dart';
import '../../data/services/firestore_service.dart';
import 'auth_provider.dart' hide firestoreServiceProvider;

class CartNotifier extends StateNotifier<List<CartItemModel>> {
  final FirestoreService _firestore;
  final String? _uid;

  CartNotifier(this._firestore, this._uid) : super([]) {
    if (_uid != null) _loadCart();
  }

  Future<void> _loadCart() async {
    if (_uid == null) return;
    final items = await _firestore.getCart(_uid!);
    state = items;
  }

  Future<void> _syncToFirestore() async {
    if (_uid == null) return;
    await _firestore.saveCart(_uid!, state);
  }

  bool contains(String productId) =>
      state.any((item) => item.productId == productId);

  int getQuantity(String productId) {
    final idx = state.indexWhere((item) => item.productId == productId);
    return idx >= 0 ? state[idx].quantity : 0;
  }

  Future<void> addItem(CartItemModel newItem) async {
    final idx = state.indexWhere((item) => item.productId == newItem.productId);
    if (idx >= 0) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == idx)
            CartItemModel.fromMap({...state[i].toMap(), 'quantity': state[i].quantity + 1})
          else
            state[i]
      ];
    } else {
      state = [...state, newItem];
    }
    await _syncToFirestore();
  }

  Future<void> removeItem(String productId) async {
    state = state.where((item) => item.productId != productId).toList();
    await _syncToFirestore();
  }

  Future<void> increment(String productId) async {
    state = [
      for (final item in state)
        if (item.productId == productId)
          CartItemModel.fromMap({...item.toMap(), 'quantity': item.quantity + 1})
        else
          item
    ];
    await _syncToFirestore();
  }

  Future<void> decrement(String productId) async {
    final idx = state.indexWhere((item) => item.productId == productId);
    if (idx < 0) return;
    if (state[idx].quantity <= 1) {
      await removeItem(productId);
    } else {
      state = [
        for (final item in state)
          if (item.productId == productId)
            CartItemModel.fromMap({...item.toMap(), 'quantity': item.quantity - 1})
          else
            item
      ];
      await _syncToFirestore();
    }
  }

  Future<void> clear() async {
    state = [];
    if (_uid != null) await _firestore.clearCart(_uid!);
  }

  int get totalCount => state.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => state.fold(0.0, (sum, item) => sum + item.total);

  double get deliveryFee => state.isEmpty ? 0.0 : 2.99;

  double get totalPrice => subtotal + deliveryFee;
}

final cartProvider =
StateNotifierProvider<CartNotifier, List<CartItemModel>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  final firestore = ref.watch(firestoreServiceProvider);
  return CartNotifier(firestore, user?.uid);
});

// Derived providers — prevent full widget tree rebuilds
final cartCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider.notifier).totalCount;
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider.notifier).totalPrice;
});