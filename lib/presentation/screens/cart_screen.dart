// lib/presentation/screens/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import '../../data/models/cart_item_model.dart';
import '../../core/router/app_router.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items      = ref.watch(cartProvider);
    // cartNotifier accessed via ref.read when needed

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
        ),
        title: const Text('My Cart',
            style: TextStyle(color: Colors.white, fontSize: 20,
                fontWeight: FontWeight.w700)),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context, ref),
              child: const Text('Clear all',
                  style: TextStyle(color: Colors.redAccent, fontSize: 13)),
            ),
        ],
      ),
      body: items.isEmpty
          ? _EmptyCart()
          : Column(children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _CartItemTile(
                item: items[i], ref: ref),
          ),
        ),
        _OrderSummary(items: items, ref: ref),
      ]),
    );
  }

  void _confirmClear(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Clear Cart?',
                style: TextStyle(color: Colors.white, fontSize: 18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            const Text('Remove all items from your cart?',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 14)),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF2C2C2E)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Cancel',
                    style: TextStyle(color: Colors.white54)),
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(
                onPressed: () {
                  ref.read(cartProvider.notifier).clear();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                child: const Text('Clear',
                    style: TextStyle(color: Colors.white)),
              )),
            ]),
          ]),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ORDER SUMMARY
// ─────────────────────────────────────────────
class _OrderSummary extends ConsumerWidget {
  final List<CartItemModel> items;
  final WidgetRef ref;
  const _OrderSummary({required this.items, required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier    = ref.read(cartProvider.notifier);
    final subtotal    = notifier.subtotal;
    final deliveryFee = notifier.deliveryFee;
    final total       = notifier.totalPrice;
    final orderState  = ref.watch(orderNotifierProvider);
    final isLoading   = orderState is AsyncLoading;

    void placeOrder() async {
      final user = ref.read(authStateProvider).valueOrNull;
      if (user == null) {
        context.go(AppRoutes.login);
        return;
      }
      final orderId = await ref.read(orderNotifierProvider.notifier).placeOrder(
        items:   items,
        address: 'Default Address',
        userId:  user.uid,
      );
      if (orderId != null && context.mounted) {
        _showOrderSuccess(context, ref);
      }
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      decoration: const BoxDecoration(
        color: Color(0xFF141414),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: Color(0xFF2C2C2E), width: 1)),
      ),
      child: Column(children: [
        _SummaryRow('Subtotal',     '\$${subtotal.toStringAsFixed(2)}'),
        const SizedBox(height: 8),
        _SummaryRow('Delivery fee', '\$${deliveryFee.toStringAsFixed(2)}'),
        const SizedBox(height: 12),
        Container(height: 1, color: const Color(0xFF2C2C2E)),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Total', style: TextStyle(color: Colors.white,
              fontSize: 16, fontWeight: FontWeight.w700)),
          Text('\$${total.toStringAsFixed(2)}',
              style: const TextStyle(color: Color(0xFF2ECC71),
                  fontSize: 18, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity, height: 56,
          child: ElevatedButton(
            onPressed: isLoading ? null : placeOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2ECC71),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(35)),
              elevation: 0,
            ),
            child: isLoading
                ? const SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5))
                : Text('Place Order  •  \$${total.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white, fontSize: 16,
                    fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    );
  }

  void _showOrderSuccess(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 72, height: 72,
              decoration: const BoxDecoration(
                  color: Color(0xFF2ECC71), shape: BoxShape.circle),
              child: const Icon(Icons.check, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 20),
            const Text('Order Placed!',
                style: TextStyle(color: Colors.white, fontSize: 20,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            const Text(
                'Your order has been placed successfully.\nWe\'ll deliver it shortly!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60,
                    fontSize: 14, height: 1.5)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.go(AppRoutes.home);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                child: const Text('Back to Home',
                    style: TextStyle(color: Colors.white, fontSize: 15,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  const _SummaryRow(this.label, this.value);
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(color: Colors.white54, fontSize: 14)),
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 14,
          fontWeight: FontWeight.w600)),
    ],
  );
}

// ─────────────────────────────────────────────
// CART ITEM TILE
// ─────────────────────────────────────────────
class _CartItemTile extends ConsumerWidget {
  final CartItemModel item;
  final WidgetRef ref;
  const _CartItemTile({required this.item, required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2C2C2E), width: 1),
      ),
      child: Row(children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(color: const Color(0xFF2C2C2E),
              borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(item.emoji,
              style: const TextStyle(fontSize: 34))),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.name, maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(item.category,
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
            const SizedBox(height: 8),
            Text(item.formattedTotal,
                style: const TextStyle(color: Color(0xFF2ECC71),
                    fontSize: 15, fontWeight: FontWeight.w700)),
          ],
        )),
        Column(children: [
          GestureDetector(
            onTap: () => cart.removeItem(item.productId),
            child: Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.delete_outline,
                  color: Colors.redAccent, size: 16),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            _QtyBtn(Icons.remove, () => cart.decrement(item.productId), false),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text('${item.quantity}',
                  style: const TextStyle(color: Colors.white, fontSize: 15,
                      fontWeight: FontWeight.w700)),
            ),
            _QtyBtn(Icons.add, () => cart.increment(item.productId), true),
          ]),
        ]),
      ]),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isAdd;
  const _QtyBtn(this.icon, this.onTap, this.isAdd);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        color: isAdd ? const Color(0xFF2ECC71) : const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon,
          color: isAdd ? Colors.white : Colors.white70, size: 16),
    ),
  );
}

// ─────────────────────────────────────────────
// EMPTY CART
// ─────────────────────────────────────────────
class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 100, height: 100,
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF2C2C2E), width: 1),
        ),
        child: const Center(child: Text('🛒',
            style: TextStyle(fontSize: 46))),
      ),
      const SizedBox(height: 20),
      const Text('Your cart is empty',
          style: TextStyle(color: Colors.white, fontSize: 18,
              fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      const Text('Add items from the menu to get started',
          style: TextStyle(color: Colors.white38, fontSize: 14)),
      const SizedBox(height: 28),
      GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF2ECC71),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Text('Browse Menu',
              style: TextStyle(color: Colors.white, fontSize: 15,
                  fontWeight: FontWeight.w600)),
        ),
      ),
    ]),
  );
}