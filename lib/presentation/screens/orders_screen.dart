// lib/presentation/screens/orders_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/product_provider.dart';
import '../../data/models/order_model.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
        ),
        title: const Text('My Orders',
            style: TextStyle(color: Colors.white, fontSize: 20,
                fontWeight: FontWeight.w700)),
      ),
      body: ordersAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: Color(0xFF2ECC71))),
        error: (e, _) => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.error_outline, color: Colors.white38, size: 48),
            const SizedBox(height: 12),
            const Text('Failed to load orders',
                style: TextStyle(color: Colors.white54, fontSize: 16)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => ref.invalidate(ordersProvider),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71)),
              child: const Text('Retry',
                  style: TextStyle(color: Colors.white)),
            ),
          ]),
        ),
        data: (orders) {
          if (orders.isEmpty) {
            return Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('📦', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                const Text('No orders yet',
                    style: TextStyle(color: Colors.white,
                        fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('Your order history will appear here',
                    style: TextStyle(color: Colors.white38, fontSize: 14)),
              ],
            ));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _OrderTile(order: orders[i]),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final OrderModel order;
  const _OrderTile({required this.order});

  Color get _statusColor {
    switch (order.status) {
      case 'delivered':  return const Color(0xFF2ECC71);
      case 'cancelled':  return const Color(0xFFE74C3C);
      case 'preparing':  return const Color(0xFFF39C12);
      case 'delivering': return const Color(0xFF3498DB);
      default:           return const Color(0xFF9B59B6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final emoji = order.items.isNotEmpty ? order.items.first.emoji : '🍽️';
    final itemSummary = order.items.map((i) => '${i.quantity}x ${i.name}').join(', ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2C2C2E), width: 1),
      ),
      child: Row(children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(color: const Color(0xFF2C2C2E),
              borderRadius: BorderRadius.circular(14)),
          child: Center(child: Text(emoji,
              style: const TextStyle(fontSize: 26))),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('#${order.id.substring(0, 8).toUpperCase()}',
                      style: const TextStyle(color: Colors.white, fontSize: 14,
                          fontWeight: FontWeight.w700)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(order.statusLabel,
                        style: TextStyle(color: _statusColor,
                            fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                ]),
            const SizedBox(height: 5),
            Text(itemSummary, maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 5),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatDate(order.createdAt),
                      style: const TextStyle(color: Colors.white38, fontSize: 11)),
                  Text('\$${order.total.toStringAsFixed(2)}',
                      style: const TextStyle(color: Color(0xFF2ECC71),
                          fontSize: 14, fontWeight: FontWeight.w700)),
                ]),
          ],
        )),
      ]),
    );
  }

  String _formatDate(DateTime dt) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}