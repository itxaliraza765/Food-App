// lib/presentation/screens/favourites_screen.dart
import 'package:flutter/material.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});
  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final List<Map<String, dynamic>> _favourites = [
    {"name": "Classic Beef Burger", "category": "Burger", "price": "\$8.99",  "emoji": "🍔", "rating": 4.8},
    {"name": "Pepperoni Feast",      "category": "Pizza",  "price": "\$12.99", "emoji": "🍕", "rating": 4.9},
    {"name": "Beef Ramen",           "category": "Noodles","price": "\$11.99", "emoji": "🍜", "rating": 4.8},
    {"name": "Chicken Wings (12pc)", "category": "Chicken","price": "\$14.99", "emoji": "🍗", "rating": 4.9},
    {"name": "Chocolate Lava Cake",  "category": "Cake",   "price": "\$6.99",  "emoji": "🎂", "rating": 4.9},
    {"name": "Mushroom Risotto",     "category": "Vegetar..","price": "\$13.99","emoji": "🥗", "rating": 4.8},
  ];

  void _remove(int i) {
    setState(() => _favourites.removeAt(i));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF1C1C1E),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 1),
        content: const Text("Removed from favourites",
            style: TextStyle(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: _buildAppBar(context, "Favourites"),
      body: _favourites.isEmpty
          ? _EmptyState(emoji: "❤️", message: "No favourites yet",
          sub: "Add items you love to find them easily")
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _favourites.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final f = _favourites[i];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C1E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF2C2C2E), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C2C2E),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(child: Text(f["emoji"] as String,
                      style: const TextStyle(fontSize: 28))),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f["name"] as String,
                          style: const TextStyle(color: Colors.white,
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.star, color: Color(0xFFE67E22), size: 12),
                        const SizedBox(width: 3),
                        Text("${f["rating"]}",
                            style: const TextStyle(color: Color(0xFFE67E22),
                                fontSize: 11)),
                        const SizedBox(width: 8),
                        Text(f["category"] as String,
                            style: const TextStyle(color: Colors.white38,
                                fontSize: 11)),
                      ]),
                      const SizedBox(height: 4),
                      Text(f["price"] as String,
                          style: const TextStyle(color: Color(0xFF2ECC71),
                              fontSize: 14, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _remove(i),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.favorite,
                        color: Colors.redAccent, size: 18),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

PreferredSizeWidget _buildAppBar(BuildContext context, String title) {
  return AppBar(
    backgroundColor: const Color(0xFF0D0D0D),
    elevation: 0,
    leading: GestureDetector(
      onTap: () => Navigator.pop(context),
      child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
    ),
    title: Text(title,
        style: const TextStyle(color: Colors.white, fontSize: 20,
            fontWeight: FontWeight.w700)),
  );
}

class _EmptyState extends StatelessWidget {
  final String emoji, message, sub;
  const _EmptyState({required this.emoji, required this.message, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(sub, style: const TextStyle(color: Colors.white38, fontSize: 14),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}