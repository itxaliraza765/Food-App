// lib/presentation/screens/phone_login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/validators.dart';

// ── Country data ──────────────────────────────────────────────────────────────
class _Country {
  final String name, flag, code;
  const _Country(this.name, this.flag, this.code);
}

const List<_Country> _countries = [
  _Country('Afghanistan',           '🇦🇫', '+93'),
  _Country('Albania',               '🇦🇱', '+355'),
  _Country('Algeria',               '🇩🇿', '+213'),
  _Country('Argentina',             '🇦🇷', '+54'),
  _Country('Australia',             '🇦🇺', '+61'),
  _Country('Austria',               '🇦🇹', '+43'),
  _Country('Bangladesh',            '🇧🇩', '+880'),
  _Country('Belgium',               '🇧🇪', '+32'),
  _Country('Brazil',                '🇧🇷', '+55'),
  _Country('Canada',                '🇨🇦', '+1'),
  _Country('China',                 '🇨🇳', '+86'),
  _Country('Colombia',              '🇨🇴', '+57'),
  _Country('Denmark',               '🇩🇰', '+45'),
  _Country('Egypt',                 '🇪🇬', '+20'),
  _Country('Ethiopia',              '🇪🇹', '+251'),
  _Country('Finland',               '🇫🇮', '+358'),
  _Country('France',                '🇫🇷', '+33'),
  _Country('Germany',               '🇩🇪', '+49'),
  _Country('Ghana',                 '🇬🇭', '+233'),
  _Country('Greece',                '🇬🇷', '+30'),
  _Country('Hong Kong',             '🇭🇰', '+852'),
  _Country('Hungary',               '🇭🇺', '+36'),
  _Country('India',                 '🇮🇳', '+91'),
  _Country('Indonesia',             '🇮🇩', '+62'),
  _Country('Iran',                  '🇮🇷', '+98'),
  _Country('Iraq',                  '🇮🇶', '+964'),
  _Country('Ireland',               '🇮🇪', '+353'),
  _Country('Israel',                '🇮🇱', '+972'),
  _Country('Italy',                 '🇮🇹', '+39'),
  _Country('Japan',                 '🇯🇵', '+81'),
  _Country('Jordan',                '🇯🇴', '+962'),
  _Country('Kenya',                 '🇰🇪', '+254'),
  _Country('Kuwait',                '🇰🇼', '+965'),
  _Country('Lebanon',               '🇱🇧', '+961'),
  _Country('Malaysia',              '🇲🇾', '+60'),
  _Country('Mexico',                '🇲🇽', '+52'),
  _Country('Morocco',               '🇲🇦', '+212'),
  _Country('Netherlands',           '🇳🇱', '+31'),
  _Country('New Zealand',           '🇳🇿', '+64'),
  _Country('Nigeria',               '🇳🇬', '+234'),
  _Country('Norway',                '🇳🇴', '+47'),
  _Country('Oman',                  '🇴🇲', '+968'),
  _Country('Pakistan',              '🇵🇰', '+92'),
  _Country('Palestine',             '🇵🇸', '+970'),
  _Country('Philippines',           '🇵🇭', '+63'),
  _Country('Poland',                '🇵🇱', '+48'),
  _Country('Portugal',              '🇵🇹', '+351'),
  _Country('Qatar',                 '🇶🇦', '+974'),
  _Country('Romania',               '🇷🇴', '+40'),
  _Country('Russia',                '🇷🇺', '+7'),
  _Country('Saudi Arabia',          '🇸🇦', '+966'),
  _Country('Singapore',             '🇸🇬', '+65'),
  _Country('South Africa',          '🇿🇦', '+27'),
  _Country('South Korea',           '🇰🇷', '+82'),
  _Country('Spain',                 '🇪🇸', '+34'),
  _Country('Sri Lanka',             '🇱🇰', '+94'),
  _Country('Sudan',                 '🇸🇩', '+249'),
  _Country('Sweden',                '🇸🇪', '+46'),
  _Country('Switzerland',           '🇨🇭', '+41'),
  _Country('Syria',                 '🇸🇾', '+963'),
  _Country('Taiwan',                '🇹🇼', '+886'),
  _Country('Tanzania',              '🇹🇿', '+255'),
  _Country('Thailand',              '🇹🇭', '+66'),
  _Country('Tunisia',               '🇹🇳', '+216'),
  _Country('Turkey',                '🇹🇷', '+90'),
  _Country('UAE',                   '🇦🇪', '+971'),
  _Country('Uganda',                '🇺🇬', '+256'),
  _Country('Ukraine',               '🇺🇦', '+380'),
  _Country('United Kingdom',        '🇬🇧', '+44'),
  _Country('United States',         '🇺🇸', '+1'),
  _Country('Venezuela',             '🇻🇪', '+58'),
  _Country('Vietnam',               '🇻🇳', '+84'),
  _Country('Yemen',                 '🇾🇪', '+967'),
];

// ── Screen ────────────────────────────────────────────────────────────────────
class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});
  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey         = GlobalKey<FormState>();
  bool   _isLoading      = false;
  String _error          = '';

  // Default: United States
  _Country _selectedCountry = _countries.firstWhere((c) => c.name == 'United States');

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOTP() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() { _isLoading = true; _error = ''; });

    final fullPhone = '${_selectedCountry.code}${_phoneController.text.trim()}';

    await ref.read(authServiceProvider).sendOTP(
      phoneNumber: fullPhone,
      onCodeSent: (verificationId) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        context.push(AppRoutes.otp, extra: {
          'verificationId': verificationId,
          'phoneNumber':    fullPhone,
        });
      },
      onError: (error) {
        if (!mounted) return;
        setState(() { _isLoading = false; _error = error; });
      },
    );
  }

  void _showCountryPicker() {
    final searchController = TextEditingController();
    List<_Country> filtered = List.from(_countries);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (_, scrollController) => Column(children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.white24,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text('Select Country',
                style: TextStyle(color: Colors.white, fontSize: 17,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search country...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(Icons.search, color: Colors.white38),
                  filled: true,
                  fillColor: const Color(0xFF2C2C2E),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onChanged: (q) {
                  setModalState(() {
                    filtered = _countries
                        .where((c) =>
                    c.name.toLowerCase().contains(q.toLowerCase()) ||
                        c.code.contains(q))
                        .toList();
                  });
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final c = filtered[i];
                  final isSelected = c.code == _selectedCountry.code &&
                      c.name == _selectedCountry.name;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedCountry = c);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      color: isSelected
                          ? const Color(0xFF2ECC71).withValues(alpha: 0.1)
                          : Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 13),
                      child: Row(children: [
                        Text(c.flag,
                            style: const TextStyle(fontSize: 24)),
                        const SizedBox(width: 14),
                        Expanded(child: Text(c.name,
                            style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFF2ECC71)
                                    : Colors.white,
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400))),
                        Text(c.code,
                            style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFF2ECC71)
                                    : Colors.white54,
                                fontSize: 13)),
                        if (isSelected)
                          const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(Icons.check_circle,
                                color: Color(0xFF2ECC71), size: 18),
                          ),
                      ]),
                    ),
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  child: const Icon(Icons.arrow_back,
                      color: Colors.white, size: 24),
                ),
                const SizedBox(height: 36),

                Center(
                  child: Container(
                    width: 80, height: 80,
                    decoration: const BoxDecoration(
                        color: Color(0xFF2ECC71), shape: BoxShape.circle),
                    child: const Icon(Icons.phone,
                        color: Colors.white, size: 42),
                  ),
                ),
                const SizedBox(height: 20),
                const Center(
                  child: Text('Sign in with Phone',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 24,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text('We will send you a verification code',
                      style: TextStyle(color: Colors.white54, fontSize: 14)),
                ),

                if (_error.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE74C3C).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFE74C3C).withValues(alpha: 0.4)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.error_outline,
                          color: Color(0xFFE74C3C), size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error,
                          style: const TextStyle(
                              color: Color(0xFFE74C3C), fontSize: 13))),
                    ]),
                  ),
                ],

                const SizedBox(height: 36),

                // Label
                const Text('Phone Number',
                    style: TextStyle(color: Colors.white70, fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),

                // Phone field with country picker
                FormField<String>(
                  validator: (_) => Validators.phone(_phoneController.text),
                  builder: (state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 58,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C1C1E),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: state.hasError
                                ? const Color(0xFFE74C3C)
                                : const Color(0xFF2C2C2E),
                          ),
                        ),
                        child: Row(children: [
                          // Country picker button
                          GestureDetector(
                            onTap: _showCountryPicker,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                border: Border(right: BorderSide(
                                    color: const Color(0xFF2C2C2E))),
                              ),
                              child: Row(mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(_selectedCountry.flag,
                                        style: const TextStyle(fontSize: 22)),
                                    const SizedBox(width: 6),
                                    Text(_selectedCountry.code,
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500)),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.arrow_drop_down,
                                        color: Colors.white38, size: 18),
                                  ]),
                            ),
                          ),
                          // Phone number input
                          Expanded(child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 15),
                            onChanged: (_) =>
                                state.didChange(_phoneController.text),
                            decoration: const InputDecoration(
                              hintText: '300 000 0000',
                              hintStyle: TextStyle(
                                  color: Colors.white30, fontSize: 15),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12),
                            ),
                          )),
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
                ),

                const SizedBox(height: 8),
                Text(
                  'Example: ${_selectedCountry.code} 300 000 0000',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendOTP,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2ECC71),
                      disabledBackgroundColor:
                      const Color(0xFF2ECC71).withValues(alpha: 0.6),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                        : const Text('Send OTP Code',
                        style: TextStyle(fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ),
                ),

                const SizedBox(height: 28),
                Center(
                  child: Row(mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account? ",
                            style: TextStyle(
                                fontSize: 14, color: Colors.white60)),
                        GestureDetector(
                          onTap: () => context.push(AppRoutes.signup),
                          child: const Text('Sign Up',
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
}
