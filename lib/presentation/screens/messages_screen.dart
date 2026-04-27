// lib/presentation/screens/messages_screen.dart
import 'package:flutter/material.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});
  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final List<Map<String, dynamic>> _chats = [
    {"name": "Food App Support", "last": "Your order has been confirmed! 🎉", "time": "2m",  "unread": 2, "emoji": "🍔", "online": true},
    {"name": "Delivery Agent",   "last": "I'm 5 minutes away from your location", "time": "15m", "unread": 1, "emoji": "🛵", "online": true},
    {"name": "Promotions",       "last": "🎁 Use code FOOD20 for 20% off today!", "time": "1h",  "unread": 0, "emoji": "📢", "online": false},
    {"name": "Order #1039",      "last": "Your order was delivered. Rate us!", "time": "2h",  "unread": 0, "emoji": "✅", "online": false},
    {"name": "Order #1035",      "last": "Your order was cancelled. Refund initiated.", "time": "Mar 2", "unread": 0, "emoji": "❌", "online": false},
  ];

  String _selected = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        automaticallyImplyLeading: false,
        elevation: 0,
        title: const Text("Messages",
            style: TextStyle(color: Colors.white, fontSize: 22,
                fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.edit_outlined, color: Colors.white70, size: 22),
          ),
        ],
      ),
      body: _selected.isEmpty
          ? _ChatList(chats: _chats, onTap: (name) => setState(() => _selected = name))
          : _ChatDetail(
        name: _selected,
        emoji: _chats.firstWhere((c) => c["name"] == _selected)["emoji"],
        onBack: () => setState(() => _selected = ""),
      ),
    );
  }
}

class _ChatList extends StatelessWidget {
  final List<Map<String, dynamic>> chats;
  final Function(String) onTap;
  const _ChatList({required this.chats, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: chats.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (_, i) {
        final c = chats[i];
        final hasUnread = (c["unread"] as int) > 0;
        return GestureDetector(
          onTap: () => onTap(c["name"] as String),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: hasUnread
                  ? const Color(0xFF2ECC71).withValues(alpha: 0.05)
                  : const Color(0xFF1C1C1E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasUnread
                    ? const Color(0xFF2ECC71).withValues(alpha: 0.2)
                    : const Color(0xFF2C2C2E),
                width: 1,
              ),
            ),
            child: Row(children: [
              Stack(children: [
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C2C2E),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: Text(c["emoji"] as String,
                      style: const TextStyle(fontSize: 24))),
                ),
                if (c["online"] as bool)
                  Positioned(right: 2, bottom: 2,
                    child: Container(width: 12, height: 12,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2ECC71),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF0D0D0D), width: 2),
                        )),
                  ),
              ]),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(c["name"] as String,
                            style: TextStyle(
                                color: hasUnread ? Colors.white : Colors.white70,
                                fontSize: 14,
                                fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500)),
                        Text(c["time"] as String,
                            style: TextStyle(
                                color: hasUnread
                                    ? const Color(0xFF2ECC71)
                                    : Colors.white38,
                                fontSize: 11)),
                      ]),
                  const SizedBox(height: 4),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(c["last"] as String,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: hasUnread ? Colors.white54 : Colors.white30,
                                fontSize: 12))),
                        if ((c["unread"] as int) > 0)
                          Container(
                            width: 20, height: 20,
                            decoration: const BoxDecoration(
                                color: Color(0xFF2ECC71), shape: BoxShape.circle),
                            child: Center(child: Text("${c["unread"]}",
                                style: const TextStyle(color: Colors.white,
                                    fontSize: 10, fontWeight: FontWeight.w700))),
                          ),
                      ]),
                ],
              )),
            ]),
          ),
        );
      },
    );
  }
}

class _ChatDetail extends StatefulWidget {
  final String name, emoji;
  final VoidCallback onBack;
  const _ChatDetail({required this.name, required this.emoji, required this.onBack});
  @override
  State<_ChatDetail> createState() => _ChatDetailState();
}

class _ChatDetailState extends State<_ChatDetail> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<Map<String, dynamic>> _messages = [
    {"text": "Hello! How can we help you today?", "me": false, "time": "10:01"},
    {"text": "Hi! I wanted to ask about my order.", "me": true,  "time": "10:02"},
    {"text": "Sure! Please share your order ID.", "me": false, "time": "10:02"},
    {"text": "It's #ORD-1042", "me": true,  "time": "10:03"},
    {"text": "Your order has been confirmed and is being prepared! 🎉", "me": false, "time": "10:03"},
  ];

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      _messages.add({"text": _controller.text.trim(), "me": true, "time": "Now"});
      _controller.clear();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() => _messages.add({
        "text": "Thanks for reaching out! Our team will respond shortly. 😊",
        "me": false, "time": "Now"
      }));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // Header
      Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFF2C2C2E), width: 1)),
        ),
        child: Row(children: [
          GestureDetector(onTap: widget.onBack,
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 22)),
          const SizedBox(width: 14),
          Text(widget.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.name, style: const TextStyle(color: Colors.white,
                fontSize: 15, fontWeight: FontWeight.w700)),
            const Text("Online", style: TextStyle(color: Color(0xFF2ECC71), fontSize: 11)),
          ]),
        ]),
      ),
      // Messages
      Expanded(child: ListView.builder(
        controller: _scroll,
        padding: const EdgeInsets.all(16),
        itemCount: _messages.length,
        itemBuilder: (_, i) {
          final m = _messages[i];
          final isMe = m["me"] as bool;
          return Align(
            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xFF2ECC71) : const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(m["text"] as String,
                    style: TextStyle(
                        color: isMe ? Colors.white : Colors.white70,
                        fontSize: 13, height: 1.4)),
                const SizedBox(height: 4),
                Text(m["time"] as String,
                    style: TextStyle(
                        color: isMe ? Colors.white70 : Colors.white30,
                        fontSize: 9)),
              ]),
            ),
          );
        },
      )),
      // Input
      Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF2C2C2E), width: 1)),
        ),
        child: Row(children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF2C2C2E), width: 1),
              ),
              child: TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: "Type a message...",
                  hintStyle: TextStyle(color: Colors.white30, fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _send,
            child: Container(
              width: 46, height: 46,
              decoration: const BoxDecoration(
                  color: Color(0xFF2ECC71), shape: BoxShape.circle),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ]),
      ),
    ]);
  }
}