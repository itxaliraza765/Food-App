// lib/presentation/screens/address_screen.dart
import 'package:flutter/material.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});
  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  int _selected = 0;
  final List<Map<String, String>> _addresses = [
    {"label": "Home",   "address": "123 Main Street, Apt 4B\nNew York, NY 10001", "icon": "🏠"},
    {"label": "Work",   "address": "456 Business Ave, Floor 3\nNew York, NY 10002", "icon": "🏢"},
    {"label": "Other",  "address": "789 Park Road\nBrooklyn, NY 11201",            "icon": "📍"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: _buildAppBar(context, "Delivery Address"),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _addresses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final a = _addresses[i];
                final isSelected = _selected == i;
                return GestureDetector(
                  onTap: () => setState(() => _selected = i),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF2ECC71)
                            : const Color(0xFF2C2C2E),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48, height: 48,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF2ECC71).withValues(alpha: 0.15)
                                : const Color(0xFF2C2C2E),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Center(child: Text(a["icon"]!,
                              style: const TextStyle(fontSize: 22))),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a["label"]!,
                                  style: TextStyle(
                                      color: isSelected
                                          ? const Color(0xFF2ECC71)
                                          : Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(a["address"]!,
                                  style: const TextStyle(color: Colors.white54,
                                      fontSize: 12, height: 1.5)),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(Icons.check_circle,
                              color: Color(0xFF2ECC71), size: 22),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            child: SizedBox(
              width: double.infinity, height: 54,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add_location_alt_outlined,
                    color: Colors.white, size: 20),
                label: const Text("Add New Address",
                    style: TextStyle(color: Colors.white, fontSize: 15,
                        fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35)),
                  elevation: 0,
                ),
              ),
            ),
          ),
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