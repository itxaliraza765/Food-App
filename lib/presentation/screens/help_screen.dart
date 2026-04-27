// lib/presentation/screens/help_screen.dart
import 'package:flutter/material.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});
  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final List<Map<String, dynamic>> _faqs = [
    {"q": "How do I track my order?",        "a": "Go to My Orders and tap on any active order to see real-time tracking.", "open": false},
    {"q": "Can I cancel my order?",           "a": "You can cancel within 5 minutes of placing. Go to My Orders and tap Cancel.", "open": false},
    {"q": "What payment methods are accepted?","a": "We accept Visa, Mastercard, Apple Pay, and Cash on Delivery.", "open": false},
    {"q": "How long does delivery take?",     "a": "Average delivery time is 25–40 minutes depending on your location.", "open": false},
    {"q": "Is there a minimum order amount?", "a": "Yes, minimum order is \$5.00 excluding delivery fee.", "open": false},
    {"q": "How do I change my address?",      "a": "Go to Delivery Address from the menu and tap Add New Address.", "open": false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: _buildAppBar(context, "Help & Support"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact Us Section
            const Text("Contact Us",
                style: TextStyle(color: Colors.white, fontSize: 16,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _ContactCard(emoji: "💬", label: "Live Chat",   sub: "Available 24/7")),
                const SizedBox(width: 12),
                Expanded(child: _ContactCard(emoji: "📞", label: "Call Us",     sub: "+1 800 FOOD APP")),
                const SizedBox(width: 12),
                Expanded(child: _ContactCard(emoji: "📧", label: "Email",       sub: "support@food.app")),
              ],
            ),
            const SizedBox(height: 28),

            // FAQ Section
            const Text("Frequently Asked Questions",
                style: TextStyle(color: Colors.white, fontSize: 16,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ..._faqs.asMap().entries.map((entry) {
              final i = entry.key;
              final faq = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: faq["open"] as bool
                        ? const Color(0xFF2ECC71).withValues(alpha: 0.4)
                        : const Color(0xFF2C2C2E),
                    width: 1,
                  ),
                ),
                child: GestureDetector(
                  onTap: () => setState(() => _faqs[i]["open"] = !(_faqs[i]["open"] as bool)),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(faq["q"] as String,
                                  style: TextStyle(
                                      color: faq["open"] as bool
                                          ? const Color(0xFF2ECC71)
                                          : Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ),
                            Icon(
                              faq["open"] as bool
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: faq["open"] as bool
                                  ? const Color(0xFF2ECC71)
                                  : Colors.white38,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                      if (faq["open"] as bool)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                          child: Text(faq["a"] as String,
                              style: const TextStyle(color: Colors.white54,
                                  fontSize: 12, height: 1.5)),
                        ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final String emoji, label, sub;
  const _ContactCard({required this.emoji, required this.label, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2C2C2E), width: 1),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.white,
              fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(color: Colors.white38,
              fontSize: 9), textAlign: TextAlign.center),
        ],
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