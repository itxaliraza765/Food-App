// lib/presentation/screens/category_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../../data/models/product_model.dart';
import '../../data/models/cart_item_model.dart';
import '../../core/router/app_router.dart';

const Map<String, Color> _categoryColors = {
  'Burger':    Color(0xFFE67E22),
  'Pizza':     Color(0xFFE74C3C),
  'Noodles':   Color(0xFFF39C12),
  'Chicken':   Color(0xFFE67E22),
  'Vegetar..': Color(0xFF2ECC71),
  'Cake':      Color(0xFFE91E8C),
  'Beer':      Color(0xFFF1C40F),
  'Others':    Color(0xFF9B59B6),
};

class CategoryScreen extends ConsumerWidget {
  final String category;
  const CategoryScreen({super.key, required this.category});

  Color get accentColor =>
      _categoryColors[category] ?? const Color(0xFF2ECC71);

  String get displayName =>
      category == 'Vegetar..' ? 'Vegetarian' : category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsByCategoryProvider(category));
    final cartCount     = ref.watch(cartCountProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
        ),
        title: Text(displayName,
            style: const TextStyle(color: Colors.white, fontSize: 20,
                fontWeight: FontWeight.w700)),
        actions: [
          Stack(children: [
            IconButton(
              onPressed: () => context.push(AppRoutes.cart),
              icon: const Icon(Icons.shopping_cart_outlined,
                  color: Colors.white, size: 26),
            ),
            if (cartCount > 0)
              Positioned(right: 8, top: 8,
                  child: Container(
                    width: 18, height: 18,
                    decoration: BoxDecoration(
                        color: accentColor, shape: BoxShape.circle),
                    child: Center(child: Text('$cartCount',
                        style: const TextStyle(color: Colors.white,
                            fontSize: 10, fontWeight: FontWeight.w700))),
                  )),
          ]),
        ],
      ),
      body: productsAsync.when(
        loading: () => _buildShimmer(),
        error:   (e, _) => Center(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.white38, size: 48),
            const SizedBox(height: 16),
            Text('Failed to load products', style: const TextStyle(
                color: Colors.white54, fontSize: 16)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => ref.invalidate(productsByCategoryProvider(category)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71)),
              child: const Text('Retry',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        )),
        data: (products) {
          if (products.isEmpty) {
            return Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_categoryEmoji(), style: const TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                const Text('No products available',
                    style: TextStyle(color: Colors.white54, fontSize: 16)),
              ],
            ));
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.56,
              ),
              itemBuilder: (_, i) => _ProductCard(
                product: products[i],
                accentColor: accentColor,
              ),
            ),
          );
        },
      ),
    );
  }

  String _categoryEmoji() {
    const emojis = {
      'Burger': '🍔', 'Pizza': '🍕', 'Noodles': '🍜',
      'Chicken': '🍗', 'Vegetar..': '🥗', 'Cake': '🎂',
      'Beer': '🍺', 'Others': '🥪',
    };
    return emojis[category] ?? '🍽️';
  }

  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        itemCount: 6,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.56,
        ),
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1E),
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PRODUCT CARD
// ─────────────────────────────────────────────
class _ProductCard extends ConsumerWidget {
  final ProductModel product;
  final Color accentColor;
  const _ProductCard({required this.product, required this.accentColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart    = ref.watch(cartProvider.notifier);
    final inCart  = cart.contains(product.id);

    void addToCart() {
      ref.read(cartProvider.notifier).addItem(CartItemModel(
        productId:   product.id,
        name:        product.name,
        description: product.description,
        price:       product.price,
        emoji:       product.emoji,
        category:    product.category,
        rating:      product.rating,
      ));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          Text(product.emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(child: Text('${product.name} added to cart',
              style: const TextStyle(color: Colors.white, fontSize: 13))),
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              context.push(AppRoutes.cart);
            },
            child: const Text('View Cart',
                style: TextStyle(color: Color(0xFF2ECC71),
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ]),
      ));
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: inCart
              ? accentColor.withValues(alpha: 0.6)
              : const Color(0xFF2C2C2E),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Container(
              height: 110,
              width: double.infinity,
              color: accentColor.withValues(alpha: 0.1),
              child: product.imageUrl.isNotEmpty
                  ? Image.network(product.imageUrl, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Center(
                      child: Text(product.emoji,
                          style: const TextStyle(fontSize: 56))))
                  : Center(child: Text(product.emoji,
                  style: const TextStyle(fontSize: 56))),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  Icon(Icons.star, color: accentColor, size: 12),
                  const SizedBox(width: 3),
                  Text('${product.rating}', style: TextStyle(
                      color: accentColor, fontSize: 11,
                      fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 4),
                Text(product.name, maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13,
                        fontWeight: FontWeight.w600, height: 1.3)),
                const SizedBox(height: 3),
                Text(product.description, maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white38,
                        fontSize: 10, height: 1.4)),
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(product.formattedPrice,
                          style: TextStyle(color: accentColor, fontSize: 15,
                              fontWeight: FontWeight.w700)),
                      GestureDetector(
                        onTap: addToCart,
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: inCart
                                ? accentColor
                                : accentColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            inCart ? Icons.check : Icons.add,
                            color: inCart ? Colors.white : accentColor,
                            size: 18,
                          ),
                        ),
                      ),
                    ]),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}