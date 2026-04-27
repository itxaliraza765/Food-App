// lib/presentation/screens/notifications_screen.dart
import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<Map<String, dynamic>> _notifications = [
    {"title": "Order Delivered! 🎉",     "body": "Your order #ORD-1042 has been delivered. Enjoy your meal!", "time": "2 min ago",  "read": false, "icon": "✅"},
    {"title": "Special Offer! 🔥",       "body": "30% off on all burgers today only. Don't miss out!",        "time": "1 hr ago",   "read": false, "icon": "🎁"},
    {"title": "Order Confirmed",          "body": "Your order #ORD-1042 has been confirmed and is being prepared.", "time": "2 hr ago","read": false,"icon": "📦"},
    {"title": "New Items Available",      "body": "Check out our new weekly specials — fresh and delicious!",  "time": "Yesterday",  "read": true,  "icon": "🍽️"},
    {"title": "Rate Your Last Order ⭐",  "body": "How was your Pepperoni Feast? Tap to leave a review.",      "time": "2 days ago", "read": true,  "icon": "⭐"},
    {"title": "Promo Code Inside 🎟️",    "body": "Use code FOOD20 to get 20% off your next order!",           "time": "3 days ago", "read": true,  "icon": "🎟️"},
  ];

  @override
  Widget build(BuildContext context) {
    final unread = _notifications.where((n) => !(n["read"] as bool)).length;
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
        ),
        title: const Text("Notifications",
            style: TextStyle(color: Colors.white, fontSize: 20,
                fontWeight: FontWeight.w700)),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () => setState(() {
                for (var n in _notifications) { n["read"] = true; }
              }),
              child: const Text("Mark all read",
                  style: TextStyle(color: Color(0xFF2ECC71), fontSize: 13)),
            ),
        ],
      ),
      body: _notifications.isEmpty
          ? _EmptyState(emoji: "🔔", message: "No notifications",
          sub: "You're all caught up!")
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final n = _notifications[i];
          final isRead = n["read"] as bool;
          return GestureDetector(
            onTap: () => setState(() => n["read"] = true),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isRead
                    ? const Color(0xFF1C1C1E)
                    : const Color(0xFF2ECC71).withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isRead
                      ? const Color(0xFF2C2C2E)
                      : const Color(0xFF2ECC71).withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C2C2E),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Center(child: Text(n["icon"] as String,
                        style: const TextStyle(fontSize: 22))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(n["title"] as String,
                                  style: TextStyle(
                                      color: isRead ? Colors.white70 : Colors.white,
                                      fontSize: 13,
                                      fontWeight: isRead
                                          ? FontWeight.w500
                                          : FontWeight.w700)),
                            ),
                            Text(n["time"] as String,
                                style: const TextStyle(
                                    color: Colors.white38, fontSize: 10)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(n["body"] as String,
                            style: const TextStyle(color: Colors.white38,
                                fontSize: 12, height: 1.4)),
                      ],
                    ),
                  ),
                  if (!isRead) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 8, height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2ECC71),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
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