// lib/presentation/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_router.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _darkMode      = true;
  bool _locationAccess = false;
  bool _emailUpdates  = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
        ),
        title: const Text('Settings',
            style: TextStyle(color: Colors.white, fontSize: 20,
                fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle('Preferences'),
            const SizedBox(height: 10),
            _ToggleTile(
              icon: Icons.notifications_none,
              label: 'Push Notifications',
              value: _notifications,
              onChanged: (v) => setState(() => _notifications = v),
            ),
            _ToggleTile(
              icon: Icons.dark_mode_outlined,
              label: 'Dark Mode',
              value: _darkMode,
              onChanged: (v) => setState(() => _darkMode = v),
            ),
            _ToggleTile(
              icon: Icons.location_on_outlined,
              label: 'Location Access',
              value: _locationAccess,
              onChanged: (v) => setState(() => _locationAccess = v),
            ),
            _ToggleTile(
              icon: Icons.email_outlined,
              label: 'Email Updates',
              value: _emailUpdates,
              onChanged: (v) => setState(() => _emailUpdates = v),
            ),
            const SizedBox(height: 24),
            _SectionTitle('Account'),
            const SizedBox(height: 10),
            _ActionTile(
              icon: Icons.lock_outline,
              label: 'Change Password',
              onTap: () {},
            ),
            _ActionTile(
              icon: Icons.privacy_tip_outlined,
              label: 'Privacy Policy',
              onTap: () {},
            ),
            _ActionTile(
              icon: Icons.description_outlined,
              label: 'Terms of Service',
              onTap: () {},
            ),
            const SizedBox(height: 24),
            _SectionTitle('Danger Zone'),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => context.go(AppRoutes.login),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: Colors.redAccent.withValues(alpha: 0.4)),
                ),
                child: const Row(children: [
                  Icon(Icons.logout, color: Colors.redAccent, size: 22),
                  SizedBox(width: 14),
                  Text('Sign Out',
                      style: TextStyle(color: Colors.redAccent,
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) => Text(title,
      style: const TextStyle(color: Colors.white54, fontSize: 12,
          fontWeight: FontWeight.w700, letterSpacing: 1.2));
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleTile({
    required this.icon, required this.label,
    required this.value, required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: const Color(0xFF1C1C1E),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF2C2C2E)),
    ),
    child: Row(children: [
      Icon(icon, color: Colors.white54, size: 22),
      const SizedBox(width: 14),
      Expanded(child: Text(label,
          style: const TextStyle(color: Colors.white, fontSize: 14,
              fontWeight: FontWeight.w500))),
      Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: const Color(0xFF2ECC71),
        activeThumbColor: Colors.white,
      ),
    ]),
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionTile({
    required this.icon, required this.label, required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2C2C2E)),
      ),
      child: Row(children: [
        Icon(icon, color: Colors.white54, size: 22),
        const SizedBox(width: 14),
        Expanded(child: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 14,
                fontWeight: FontWeight.w500))),
        const Icon(Icons.arrow_forward_ios,
            color: Colors.white24, size: 14),
      ]),
    ),
  );
}