// lib/presentation/screens/wallet_screen.dart
import 'package:flutter/material.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  static const List<Map<String, dynamic>> _transactions = [
    {"title": "Order #1042",        "amount": "-\$28.97", "date": "Mar 5",  "icon": "🍔", "credit": false},
    {"title": "Wallet Top-up",      "amount": "+\$50.00", "date": "Mar 4",  "icon": "💳", "credit": true},
    {"title": "Order #1039",        "amount": "-\$21.98", "date": "Mar 2",  "icon": "🍗", "credit": false},
    {"title": "Refund #1035",       "amount": "+\$32.97", "date": "Feb 28", "icon": "↩️", "credit": true},
    {"title": "Order #1031",        "amount": "-\$30.97", "date": "Feb 22", "icon": "🎂", "credit": false},
    {"title": "Cashback Reward",    "amount": "+\$5.00",  "date": "Feb 20", "icon": "🎁", "credit": true},
    {"title": "Order #1028",        "amount": "-\$11.99", "date": "Feb 18", "icon": "🥗", "credit": false},
    {"title": "Wallet Top-up",      "amount": "+\$30.00", "date": "Feb 15", "icon": "💳", "credit": true},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        automaticallyImplyLeading: false,
        elevation: 0,
        title: const Text("Wallet",
            style: TextStyle(color: Colors.white, fontSize: 22,
                fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        child: Column(children: [

          // ── Balance Card ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2ECC71), Color(0xFF27AE60)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [BoxShadow(
                  color: const Color(0xFF2ECC71).withValues(alpha: 0.3),
                  blurRadius: 20, offset: const Offset(0, 8),
                )],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text("Available Balance",
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 8),
                const Text("\$124.02",
                    style: TextStyle(color: Colors.white, fontSize: 40,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 20),
                Row(children: [
                  _WalletActionBtn(icon: Icons.add, label: "Top Up", onTap: () {}),
                  const SizedBox(width: 12),
                  _WalletActionBtn(icon: Icons.send_outlined, label: "Transfer", onTap: () {}),
                  const SizedBox(width: 12),
                  _WalletActionBtn(icon: Icons.history, label: "History", onTap: () {}),
                ]),
              ]),
            ),
          ),

          // ── Promo Code ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF2C2C2E), width: 1),
              ),
              child: Row(children: [
                const Text("🎟️", style: TextStyle(fontSize: 24)),
                const SizedBox(width: 14),
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Have a promo code?",
                        style: TextStyle(color: Colors.white, fontSize: 13,
                            fontWeight: FontWeight.w600)),
                    Text("Enter it to get discounts on your order",
                        style: TextStyle(color: Colors.white38, fontSize: 11)),
                  ],
                )),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2ECC71).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text("Apply",
                      style: TextStyle(color: Color(0xFF2ECC71),
                          fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
          ),

          const SizedBox(height: 24),

          // ── Transactions ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("Recent Transactions",
                      style: TextStyle(color: Colors.white, fontSize: 16,
                          fontWeight: FontWeight.w700)),
                  Text("See all", style: TextStyle(color: Color(0xFF2ECC71),
                      fontSize: 13)),
                ]),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _transactions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final t = _transactions[i];
              final isCredit = t["credit"] as bool;
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF2C2C2E), width: 1),
                ),
                child: Row(children: [
                  Container(width: 44, height: 44,
                      decoration: BoxDecoration(color: const Color(0xFF2C2C2E),
                          borderRadius: BorderRadius.circular(12)),
                      child: Center(child: Text(t["icon"] as String,
                          style: const TextStyle(fontSize: 20)))),
                  const SizedBox(width: 14),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t["title"] as String,
                          style: const TextStyle(color: Colors.white,
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      Text(t["date"] as String,
                          style: const TextStyle(color: Colors.white38, fontSize: 11)),
                    ],
                  )),
                  Text(t["amount"] as String,
                      style: TextStyle(
                          color: isCredit ? const Color(0xFF2ECC71) : Colors.white70,
                          fontSize: 14, fontWeight: FontWeight.w700)),
                ]),
              );
            },
          ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }
}

class _WalletActionBtn extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const _WalletActionBtn({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white,
            fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}