// lib/presentation/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/auth_provider.dart';
import '../../core/router/app_router.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  /// When true: shown inside HomeScreen bottom nav (no back button)
  final bool embeddedMode;
  const ProfileScreen({super.key, this.embeddedMode = false});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  bool _isEditing   = false;
  bool _isSaving    = false;
  String _avatarEmoji = '👤';
  bool _initialized   = false;

  final List<String> _avatarOptions = [
    '👤','👨','👩','🧑','👨‍🍳','👩‍🍳','🧑‍🍳','😎','🤩','😊','🦸','🧑‍💻',
    '🧔','👱','🧕','🎅','🤶','🧙','🥷','🕵️',
  ];

  @override
  void initState() {
    super.initState();
    _nameController  = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _bioController   = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _initFromUser(dynamic user) {
    if (_initialized) return;
    _initialized = true;
    _nameController.text  = user.name;
    _emailController.text = user.email;
    _phoneController.text = user.phone;
    _bioController.text   = user.bio;
    _avatarEmoji          = user.avatarEmoji;
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    try {
      final user = ref.read(currentUserProvider).valueOrNull;
      if (user != null) {
        await ref.read(firestoreServiceProvider).updateUser(
          user.copyWith(
            name:        _nameController.text.trim(),
            email:       _emailController.text.trim(),
            phone:       _phoneController.text.trim(),
            bio:         _bioController.text.trim(),
            avatarEmoji: _avatarEmoji,
          ),
        );
      }
      setState(() { _isSaving = false; _isEditing = false; });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Row(children: [
            Icon(Icons.check_circle, color: Color(0xFF2ECC71), size: 18),
            SizedBox(width: 10),
            Text('Profile updated!',
                style: TextStyle(color: Colors.white)),
          ])),
        );
      }
    } catch (e) {
      setState(() { _isSaving = false; });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e',
                style: const TextStyle(color: Colors.white)),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _pickAvatar() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white24,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('Choose Avatar',
              style: TextStyle(color: Colors.white, fontSize: 16,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12, runSpacing: 12,
            children: _avatarOptions.map((emoji) {
              final isSelected = emoji == _avatarEmoji;
              return GestureDetector(
                onTap: () {
                  setState(() => _avatarEmoji = emoji);
                  Navigator.pop(context);
                },
                child: Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF2ECC71).withValues(alpha: 0.2)
                        : const Color(0xFF2C2C2E),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF2ECC71)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Center(child: Text(emoji,
                      style: const TextStyle(fontSize: 28))),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }

  // ── Detect login provider from Firebase ────────────────────────────────────
  String get _providerLabel {
    final fbUser = FirebaseAuth.instance.currentUser;
    if (fbUser == null) return '';
    final providers = fbUser.providerData.map((p) => p.providerId).toList();
    if (providers.contains('phone'))        return 'Phone';
    if (providers.contains('google.com'))   return 'Google';
    if (providers.contains('facebook.com')) return 'Facebook';
    if (providers.contains('apple.com'))    return 'Apple';
    if (providers.contains('password'))     return 'Email';
    return '';
  }

  String get _providerIcon {
    switch (_providerLabel) {
      case 'Phone':    return '📱';
      case 'Google':   return '🔍';
      case 'Facebook': return '📘';
      case 'Apple':    return '🍎';
      case 'Email':    return '✉️';
      default:         return '🔐';
    }
  }

  String _identityLine(dynamic user) {
    switch (_providerLabel) {
      case 'Phone':
        return user.phone.isNotEmpty ? user.phone : 'Phone User';
      case 'Google':
      case 'Facebook':
      case 'Apple':
      case 'Email':
        return user.email.isNotEmpty ? user.email : user.name;
      default:
        return user.email.isNotEmpty ? user.email
            : user.phone.isNotEmpty ? user.phone : 'Guest';
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () => const Scaffold(
        backgroundColor: Color(0xFF0D0D0D),
        body: Center(child: CircularProgressIndicator(
            color: Color(0xFF2ECC71))),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: const Color(0xFF0D0D0D),
        body: Center(child: Text('Error: $e',
            style: const TextStyle(color: Colors.white54))),
      ),
      data: (user) {
        if (user != null) _initFromUser(user);
        final provider = _providerLabel;
        final isSocialLogin = ['Google', 'Facebook', 'Apple'].contains(provider);

        return Scaffold(
          backgroundColor: const Color(0xFF0D0D0D),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0D0D0D),
            elevation: 0,
            automaticallyImplyLeading: false,
            leading: widget.embeddedMode
                ? null
                : GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 24),
                  ),
            title: const Text('My Profile',
                style: TextStyle(color: Colors.white, fontSize: 20,
                    fontWeight: FontWeight.w700)),
            actions: [
              GestureDetector(
                onTap: () {
                  if (_isEditing) {
                    _saveProfile();
                  } else {
                    setState(() => _isEditing = true);
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: _isEditing
                        ? const Color(0xFF2ECC71)
                        : const Color(0xFF2ECC71).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: _isSaving
                      ? const SizedBox(width: 16, height: 16,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                      : Text(_isEditing ? 'Save' : 'Edit',
                      style: TextStyle(
                        color: _isEditing
                            ? Colors.white
                            : const Color(0xFF2ECC71),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      )),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              // ── Avatar ────────────────────────────────────
              Center(
                child: Stack(children: [
                  GestureDetector(
                    onTap: _isEditing ? _pickAvatar : null,
                    child: Container(
                      width: 96, height: 96,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2ECC71).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFF2ECC71).withValues(
                                alpha: _isEditing ? 0.8 : 0.4),
                            width: 2),
                      ),
                      child: Center(child: Text(_avatarEmoji,
                          style: const TextStyle(fontSize: 48))),
                    ),
                  ),
                  if (_isEditing)
                    Positioned(
                      right: 0, bottom: 0,
                      child: Container(
                        width: 28, height: 28,
                        decoration: const BoxDecoration(
                            color: Color(0xFF2ECC71),
                            shape: BoxShape.circle),
                        child: const Icon(Icons.edit,
                            color: Colors.white, size: 14),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 12),

              // ── Name ──────────────────────────────────────
              Text(user?.name.isNotEmpty == true ? user!.name : 'Guest',
                  style: const TextStyle(color: Colors.white, fontSize: 20,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),

              // ── Identity line ─────────────────────────────
              if (user != null)
                Text(_identityLine(user),
                    style: const TextStyle(color: Colors.white54, fontSize: 13)),
              const SizedBox(height: 10),

              // ── Login provider badge ──────────────────────
              if (provider.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2ECC71).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFF2ECC71).withValues(alpha: 0.3)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(_providerIcon,
                        style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text('Signed in with $provider',
                        style: const TextStyle(
                            color: Color(0xFF2ECC71),
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ]),
                ),

              const SizedBox(height: 28),

              // ── Edit fields ───────────────────────────────
              _ProfileField(
                label: 'Full Name',
                icon: Icons.person_outline,
                controller: _nameController,
                enabled: _isEditing,
              ),
              const SizedBox(height: 14),
              _ProfileField(
                label: 'Email Address',
                icon: Icons.email_outlined,
                controller: _emailController,
                // Don't allow editing email for social/phone logins
                enabled: _isEditing && !isSocialLogin && provider != 'Phone',
                keyboardType: TextInputType.emailAddress,
                hint: isSocialLogin ? 'Managed by $provider' : null,
              ),
              const SizedBox(height: 14),
              _ProfileField(
                label: 'Phone Number',
                icon: Icons.phone_outlined,
                controller: _phoneController,
                // Phone login: can't change phone number
                enabled: _isEditing && provider != 'Phone',
                keyboardType: TextInputType.phone,
                hint: provider == 'Phone'
                    ? 'Phone login — cannot change' : null,
              ),
              const SizedBox(height: 14),
              _ProfileField(
                label: 'Bio',
                icon: Icons.info_outline,
                controller: _bioController,
                enabled: _isEditing,
                maxLines: 3,
              ),

              const SizedBox(height: 32),

              // ── Logout ────────────────────────────────────
              SizedBox(
                width: double.infinity, height: 52,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(authNotifierProvider.notifier).signOut();
                    if (mounted) context.go(AppRoutes.login);
                  },
                  icon: const Icon(Icons.logout,
                      color: Colors.redAccent, size: 20),
                  label: const Text('Sign Out',
                      style: TextStyle(color: Colors.redAccent,
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ]),
          ),
        );
      },
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool enabled;
  final TextInputType keyboardType;
  final int maxLines;
  final String? hint;

  const _ProfileField({
    required this.label,
    required this.icon,
    required this.controller,
    required this.enabled,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.hint,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF1C1C1E),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: enabled
            ? const Color(0xFF2ECC71).withValues(alpha: 0.5)
            : const Color(0xFF2C2C2E),
      ),
    ),
    child: TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(
          color: enabled ? Colors.white : Colors.white54, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
            color: enabled ? const Color(0xFF2ECC71) : Colors.white38,
            fontSize: 12),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
        prefixIcon: Icon(icon,
            color: enabled ? const Color(0xFF2ECC71) : Colors.white38,
            size: 20),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
      ),
    ),
  );
}
