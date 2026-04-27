// lib/presentation/screens/signup_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../../core/utils/validators.dart';
import '../../core/router/app_router.dart';

class _Country {
  final String name, flag, code;
  const _Country({required this.name, required this.flag, required this.code});
}

const List<_Country> _countries = [
  _Country(name: 'United States',  flag: '🇺🇸', code: '+1'),
  _Country(name: 'United Kingdom', flag: '🇬🇧', code: '+44'),
  _Country(name: 'Pakistan',       flag: '🇵🇰', code: '+92'),
  _Country(name: 'India',          flag: '🇮🇳', code: '+91'),
  _Country(name: 'UAE',            flag: '🇦🇪', code: '+971'),
  _Country(name: 'Saudi Arabia',   flag: '🇸🇦', code: '+966'),
  _Country(name: 'Australia',      flag: '🇦🇺', code: '+61'),
  _Country(name: 'Canada',         flag: '🇨🇦', code: '+1'),
  _Country(name: 'Germany',        flag: '🇩🇪', code: '+49'),
  _Country(name: 'France',         flag: '🇫🇷', code: '+33'),
  _Country(name: 'Turkey',         flag: '🇹🇷', code: '+90'),
  _Country(name: 'Bangladesh',     flag: '🇧🇩', code: '+880'),
  _Country(name: 'Nigeria',        flag: '🇳🇬', code: '+234'),
  _Country(name: 'South Africa',   flag: '🇿🇦', code: '+27'),
  _Country(name: 'Brazil',         flag: '🇧🇷', code: '+55'),
  _Country(name: 'Japan',          flag: '🇯🇵', code: '+81'),
  _Country(name: 'China',          flag: '🇨🇳', code: '+86'),
  _Country(name: 'Egypt',          flag: '🇪🇬', code: '+20'),
  _Country(name: 'Indonesia',      flag: '🇮🇩', code: '+62'),
  _Country(name: 'Mexico',         flag: '🇲🇽', code: '+52'),
];

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});
  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey          = GlobalKey<FormState>();
  final _nameController   = TextEditingController();
  final _emailController  = TextEditingController();
  final _phoneController  = TextEditingController();
  final _passController   = TextEditingController();
  bool _obscurePass       = true;
  bool _rememberMe        = false;
  _Country _selectedCountry = _countries.first;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final user = await ref.read(authNotifierProvider.notifier).signUpWithEmail(
      email:    _emailController.text.trim(),
      password: _passController.text,
      name:     _nameController.text.trim(),
      phone:    '${_selectedCountry.code} ${_phoneController.text.trim()}',
    );

    if (user != null && mounted) {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 72, height: 72,
              decoration: const BoxDecoration(
                  color: Color(0xFF2ECC71), shape: BoxShape.circle),
              child: const Icon(Icons.check, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 20),
            const Text('Account Created!',
                style: TextStyle(color: Colors.white, fontSize: 20,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Text('Welcome, ${_nameController.text.trim()}!\nYour account has been created successfully.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60,
                    fontSize: 14, height: 1.5)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.go(AppRoutes.home);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                child: const Text('Go to Home',
                    style: TextStyle(fontSize: 15,
                        fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AsyncLoading;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                ),
                const SizedBox(height: 10),

                Center(
                  child: SizedBox(
                    height: 180,
                    child: Image.asset('assets/images/s6.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                      const Text('🍔', style: TextStyle(fontSize: 80)),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                const Center(child: Text('Create a New Account',
                    style: TextStyle(color: Colors.white, fontSize: 24,
                        fontWeight: FontWeight.w800))),

                // Error banner
                if (authState is AsyncError) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE74C3C).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFE74C3C).withValues(alpha: 0.4)),
                    ),
                    child: Text(authState.error.toString(),
                        style: const TextStyle(
                            color: Color(0xFFE74C3C), fontSize: 13)),
                  ),
                ],

                const SizedBox(height: 22),

                // Full name
                TextFormField(
                  controller: _nameController,
                  validator: Validators.fullName,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: _inputDeco('Full Name', Icons.person_outline),
                ),
                const SizedBox(height: 14),

                // Email
                TextFormField(
                  controller: _emailController,
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: _inputDeco('Email Address', Icons.mail_outline),
                ),
                const SizedBox(height: 14),

                // Phone with country picker
                _buildPhoneField(),
                const SizedBox(height: 14),

                // Password
                TextFormField(
                  controller: _passController,
                  validator: Validators.password,
                  obscureText: _obscurePass,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: _inputDeco('Password', Icons.lock_outline).copyWith(
                    suffixIcon: GestureDetector(
                      onTap: () => setState(() => _obscurePass = !_obscurePass),
                      child: Icon(
                          _obscurePass
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Colors.white38, size: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Remember me
                GestureDetector(
                  onTap: () => setState(() => _rememberMe = !_rememberMe),
                  child: Row(children: [
                    Container(
                      width: 22, height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _rememberMe
                              ? const Color(0xFF2ECC71)
                              : Colors.white38,
                          width: 2,
                        ),
                      ),
                      child: _rememberMe
                          ? const Icon(Icons.check,
                          size: 13, color: Color(0xFF2ECC71))
                          : null,
                    ),
                    const SizedBox(width: 10),
                    const Text('Remember me',
                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                  ]),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleSignUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2ECC71),
                      disabledBackgroundColor:
                      const Color(0xFF2ECC71).withValues(alpha: 0.6),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35)),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                        : const Text('Sign Up',
                        style: TextStyle(fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ),
                ),

                const SizedBox(height: 20),
                Center(
                  child: Row(mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Already having an account? > ',
                            style: TextStyle(fontSize: 14, color: Colors.white60)),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text('Sign In',
                              style: TextStyle(fontSize: 14,
                                  color: Color(0xFF2ECC71),
                                  fontWeight: FontWeight.w600)),
                        ),
                      ]),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white30, fontSize: 15),
    prefixIcon: Icon(icon, color: Colors.white38, size: 22),
    filled: true,
    fillColor: const Color(0xFF1C1C1E),
    contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 16),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2C2C2E))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2C2C2E))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2ECC71), width: 1.5)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE74C3C))),
    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE74C3C), width: 1.5)),
    errorStyle: const TextStyle(color: Color(0xFFE74C3C), fontSize: 12),
  );

  Widget _buildPhoneField() {
    return FormField<String>(
      validator: (_) => Validators.phone(_phoneController.text),
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C1E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: state.hasError
                    ? const Color(0xFFE74C3C)
                    : const Color(0xFF2C2C2E),
                width: 1.0,
              ),
            ),
            child: Row(children: [
              GestureDetector(
                onTap: () => _showCountryPicker(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(children: [
                    Text(_selectedCountry.flag,
                        style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down,
                        color: Colors.white54, size: 18),
                  ]),
                ),
              ),
              Container(width: 1, height: 24, color: const Color(0xFF2C2C2E)),
              const SizedBox(width: 10),
              Text(_selectedCountry.code,
                  style: const TextStyle(color: Colors.white60, fontSize: 15)),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  onChanged: (_) => state.didChange(_phoneController.text),
                  decoration: const InputDecoration(
                    hintText: '000 000 000',
                    hintStyle: TextStyle(color: Colors.white30, fontSize: 15),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(width: 14),
            ]),
          ),
          if (state.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(state.errorText!,
                  style: const TextStyle(
                      color: Color(0xFFE74C3C), fontSize: 12)),
            ),
        ],
      ),
    );
  }

  void _showCountryPicker() {
    final searchCtrl = TextEditingController();
    List<_Country> filtered = List.from(_countries);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 10),
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const Text('Select Country',
                style: TextStyle(color: Colors.white, fontSize: 17,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 46,
                decoration: BoxDecoration(color: const Color(0xFF2C2C2E),
                    borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const SizedBox(width: 12),
                  const Icon(Icons.search, color: Colors.white38, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(
                    controller: searchCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'Search...',
                      hintStyle: TextStyle(color: Colors.white38),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (v) => setModal(() {
                      filtered = _countries.where((c) =>
                      c.name.toLowerCase().contains(v.toLowerCase()) ||
                          c.code.contains(v)).toList();
                    }),
                  )),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final c = filtered[i];
                final isSelected = c.name == _selectedCountry.name;
                return InkWell(
                  onTap: () {
                    setState(() => _selectedCountry = c);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 13),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF2ECC71).withValues(alpha: 0.08)
                          : Colors.transparent,
                      border: Border(bottom: BorderSide(
                          color: Colors.white.withValues(alpha: 0.05))),
                    ),
                    child: Row(children: [
                      Text(c.flag, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 14),
                      Expanded(child: Text(c.name,
                          style: TextStyle(
                            color: isSelected
                                ? const Color(0xFF2ECC71)
                                : Colors.white,
                            fontSize: 15,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ))),
                      Text(c.code, style: TextStyle(
                          color: isSelected
                              ? const Color(0xFF2ECC71)
                              : Colors.white54,
                          fontSize: 14)),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.check_circle,
                            color: Color(0xFF2ECC71), size: 18),
                      ],
                    ]),
                  ),
                );
              },
            )),
          ]),
        ),
      ),
    );
  }
}