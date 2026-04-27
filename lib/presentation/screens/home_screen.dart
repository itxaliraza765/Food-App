// lib/presentation/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../../core/router/app_router.dart';
import 'messages_screen.dart';
import 'settings_screen.dart';
import 'wallet_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int  _currentIndex = 0;
  bool _sidebarOpen  = false;

  final List<Map<String, String>> _categories = const [
    {'label': 'Burger',    'emoji': '🍔'},
    {'label': 'Pizza',     'emoji': '🍕'},
    {'label': 'Noodles',   'emoji': '🍜'},
    {'label': 'Chicken',   'emoji': '🍗'},
    {'label': 'Vegetar..', 'emoji': '🥗'},
    {'label': 'Cake',      'emoji': '🎂'},
    {'label': 'Beer',      'emoji': '🍺'},
    {'label': 'Others',    'emoji': '🥪'},
  ];

  @override
  Widget build(BuildContext context) {
    final userAsync    = ref.watch(currentUserProvider);
    final user         = userAsync.valueOrNull;

    // Fallback to Firebase Auth directly if Firestore hasn't loaded yet
    final firebaseUser = FirebaseAuth.instance.currentUser;

    // Smart display name — prefer Firestore, fall back to Firebase Auth, then Guest
    final userName = (user?.name.isNotEmpty == true)
        ? user!.name
        : (user?.phone.isNotEmpty == true)
        ? user!.phone
        : (firebaseUser?.displayName?.isNotEmpty == true)
        ? firebaseUser!.displayName!
        : (firebaseUser?.email?.isNotEmpty == true)
        ? firebaseUser!.email!.split('@')[0]
        : (firebaseUser?.phoneNumber?.isNotEmpty == true)
        ? firebaseUser!.phoneNumber!
        : 'Guest';

    // Smart subtitle — prefer Firestore email, fall back to Firebase Auth email
    final userSubtitle = (user?.email.isNotEmpty == true)
        ? user!.email
        : (user?.phone.isNotEmpty == true)
        ? user!.phone
        : (firebaseUser?.email?.isNotEmpty == true)
        ? firebaseUser!.email!
        : (firebaseUser?.phoneNumber?.isNotEmpty == true)
        ? firebaseUser!.phoneNumber!
        : '';

    final avatarEmoji = user?.avatarEmoji ?? '👤';

    final List<Widget> pages = [
      _HomeBody(
        userName:     userName,
        userSubtitle: userSubtitle,
        avatarEmoji:  avatarEmoji,
        categories:   _categories,
        onProfileTap: () => setState(() => _sidebarOpen = true),
      ),
      const MessagesScreen(),
      _ProfileTabView(user: user),
      const SettingsScreen(),
      const WalletScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: ClipRect(
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(child: pages[_currentIndex]),

            if (_sidebarOpen)
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => setState(() => _sidebarOpen = false),
                  child: Container(color: Colors.black.withValues(alpha: 0.55)),
                ),
              ),

            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              left: _sidebarOpen ? 0 : -300,
              top: 0, bottom: 0, width: 280,
              child: _Sidebar(
                userName:     userName,
                userSubtitle: userSubtitle,
                avatarEmoji:  avatarEmoji,
                onClose:  () => setState(() => _sidebarOpen = false),
                onLogout: () async {
                  setState(() => _sidebarOpen = false);
                  await ref.read(authNotifierProvider.notifier).signOut();
                  if (!mounted) return;
                  context.go(AppRoutes.login);
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF141414),
          border: Border(top: BorderSide(color: Color(0xFF1C1C1E), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex:        _currentIndex,
          onTap: (i)           => setState(() => _currentIndex = i),
          backgroundColor:     const Color(0xFF141414),
          selectedItemColor:   const Color(0xFF2ECC71),
          unselectedItemColor: Colors.white38,
          showSelectedLabels:   false,
          showUnselectedLabels: false,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined),     activeIcon: Icon(Icons.home),    label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.mail_outline),      activeIcon: Icon(Icons.mail),    label: 'Messages'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline),    activeIcon: Icon(Icons.person),  label: 'Profile'),
            BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings),label: 'Settings'),
            BottomNavigationBarItem(icon: Icon(Icons.wallet_outlined),   activeIcon: Icon(Icons.wallet),  label: 'Wallet'),
          ],
        ),
      ),
    );
  }
}

// ── Profile Tab ───────────────────────────────────────────────────────────────
class _ProfileTabView extends ConsumerWidget {
  final dynamic user;
  const _ProfileTabView({this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u           = ref.watch(currentUserProvider).valueOrNull;
    final firebaseUser = FirebaseAuth.instance.currentUser;

    final name = (u?.name.isNotEmpty == true)
        ? u!.name
        : (u?.phone.isNotEmpty == true)
        ? u!.phone
        : (firebaseUser?.displayName?.isNotEmpty == true)
        ? firebaseUser!.displayName!
        : (firebaseUser?.email?.isNotEmpty == true)
        ? firebaseUser!.email!.split('@')[0]
        : 'Guest';

    final email = (u?.email.isNotEmpty == true)
        ? u!.email
        : (firebaseUser?.email ?? '');

    final phone = (u?.phone.isNotEmpty == true)
        ? u!.phone
        : (firebaseUser?.phoneNumber ?? '');

    final bio     = u?.bio         ?? '';
    final avatar  = u?.avatarEmoji ?? '👤';

    String loginInfo = '', loginLabel = '';
    if (email.isNotEmpty) {
      loginInfo  = email;
      loginLabel = 'Email';
    } else if (phone.isNotEmpty) {
      loginInfo  = phone;
      loginLabel = 'Phone';
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        automaticallyImplyLeading: false,
        elevation: 0,
        title: const Text('My Profile',
            style: TextStyle(color: Colors.white,
                fontSize: 20, fontWeight: FontWeight.w700)),
        actions: [
          GestureDetector(
            onTap: () => context.push(AppRoutes.profile),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF2ECC71).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Edit',
                  style: TextStyle(color: Color(0xFF2ECC71),
                      fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Center(
            child: Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFF2ECC71).withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(
                    color: const Color(0xFF2ECC71).withValues(alpha: 0.4),
                    width: 2),
              ),
              child: Center(child: Text(avatar,
                  style: const TextStyle(fontSize: 44))),
            ),
          ),
          const SizedBox(height: 12),
          Text(name, style: const TextStyle(color: Colors.white,
              fontSize: 20, fontWeight: FontWeight.w700)),
          if (loginInfo.isNotEmpty) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF2ECC71).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF2ECC71).withValues(alpha: 0.3)),
              ),
              child: Text('$loginLabel: $loginInfo',
                  style: const TextStyle(color: Color(0xFF2ECC71), fontSize: 12)),
            ),
          ],
          if (bio.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(bio,
                style: const TextStyle(color: Colors.white54, fontSize: 13),
                textAlign: TextAlign.center),
          ],
          const SizedBox(height: 28),
          if (name.isNotEmpty && name != 'Guest')
            _InfoTile(Icons.person_outline, 'Name', name),
          if (email.isNotEmpty)
            _InfoTile(Icons.email_outlined, 'Email', email),
          if (phone.isNotEmpty)
            _InfoTile(Icons.phone_outlined, 'Phone', phone),
          const SizedBox(height: 24),
          _QuickAction(icon: Icons.shopping_bag_outlined, label: 'My Orders',        onTap: () => context.push(AppRoutes.orders)),
          _QuickAction(icon: Icons.favorite_border,       label: 'Favourites',       onTap: () => context.push(AppRoutes.favourites)),
          _QuickAction(icon: Icons.location_on_outlined,  label: 'Delivery Address', onTap: () => context.push(AppRoutes.address)),
          _QuickAction(icon: Icons.payment_outlined,      label: 'Payment Methods',  onTap: () => context.push(AppRoutes.payment)),
        ]),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoTile(this.icon, this.label, this.value);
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
      Icon(icon, color: const Color(0xFF2ECC71), size: 20),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
      ])),
    ]),
  );
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});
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
        Icon(icon, color: Colors.white54, size: 20),
        const SizedBox(width: 14),
        Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500))),
        const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14),
      ]),
    ),
  );
}

// ── Sidebar ───────────────────────────────────────────────────────────────────
class _Sidebar extends StatelessWidget {
  final String userName, userSubtitle, avatarEmoji;
  final VoidCallback onClose, onLogout;
  const _Sidebar({
    required this.userName, required this.userSubtitle,
    required this.avatarEmoji, required this.onClose, required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF141414),
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFF2ECC71).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF2ECC71).withValues(alpha: 0.4)),
                ),
                child: Center(child: Text(avatarEmoji, style: const TextStyle(fontSize: 26))),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(userName,
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis),
                Text(userSubtitle,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                    overflow: TextOverflow.ellipsis),
              ])),
              GestureDetector(
                onTap: onClose,
                child: const Icon(Icons.close, color: Colors.white54, size: 20),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          Container(height: 1, color: const Color(0xFF1C1C1E)),
          const SizedBox(height: 8),
          _SidebarItem(icon: Icons.shopping_bag_outlined, label: 'My Orders',        onTap: () { onClose(); context.push(AppRoutes.orders); }),
          _SidebarItem(icon: Icons.favorite_border,       label: 'Favourites',       onTap: () { onClose(); context.push(AppRoutes.favourites); }),
          _SidebarItem(icon: Icons.location_on_outlined,  label: 'Delivery Address', onTap: () { onClose(); context.push(AppRoutes.address); }),
          _SidebarItem(icon: Icons.payment_outlined,      label: 'Payment Methods',  onTap: () { onClose(); context.push(AppRoutes.payment); }),
          _SidebarItem(icon: Icons.notifications_none,    label: 'Notifications',    onTap: () { onClose(); context.push(AppRoutes.notifications); }),
          _SidebarItem(icon: Icons.help_outline,          label: 'Help & Support',   onTap: () { onClose(); context.push(AppRoutes.help); }),
          const Spacer(),
          Container(height: 1, color: const Color(0xFF1C1C1E)),
          _SidebarItem(
            icon: Icons.logout,   label: 'Logout',
            iconColor: Colors.redAccent, textColor: Colors.redAccent,
            onTap: onLogout,
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor, textColor;
  const _SidebarItem({required this.icon, required this.label, required this.onTap, this.iconColor, this.textColor});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(children: [
        Icon(icon, color: iconColor ?? Colors.white54, size: 22),
        const SizedBox(width: 14),
        Text(label, style: TextStyle(color: textColor ?? Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
      ]),
    ),
  );
}

// ── Home Body ─────────────────────────────────────────────────────────────────
class _HomeBody extends ConsumerStatefulWidget {
  final String userName, userSubtitle, avatarEmoji;
  final List<Map<String, String>> categories;
  final VoidCallback onProfileTap;
  const _HomeBody({
    required this.userName, required this.userSubtitle, required this.avatarEmoji,
    required this.categories, required this.onProfileTap,
  });
  @override
  ConsumerState<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends ConsumerState<_HomeBody> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  static const List<Map<String, String>> _allProducts = [
    {'name': 'Classic Beef Burger',   'category': 'Burger'},
    {'name': 'Chicken Crispy Burger', 'category': 'Burger'},
    {'name': 'Double Smash Burger',   'category': 'Burger'},
    {'name': 'BBQ Bacon Burger',      'category': 'Burger'},
    {'name': 'Margherita Classic',    'category': 'Pizza'},
    {'name': 'Pepperoni Feast',       'category': 'Pizza'},
    {'name': 'BBQ Chicken Pizza',     'category': 'Pizza'},
    {'name': 'Four Cheese Pizza',     'category': 'Pizza'},
    {'name': 'Pad Thai',              'category': 'Noodles'},
    {'name': 'Beef Ramen',            'category': 'Noodles'},
    {'name': 'Singapore Noodles',     'category': 'Noodles'},
    {'name': 'Fried Chicken Bucket',  'category': 'Chicken'},
    {'name': 'Chicken Wings (12pc)',  'category': 'Chicken'},
    {'name': 'Nashville Hot Chicken', 'category': 'Chicken'},
    {'name': 'Chocolate Lava Cake',   'category': 'Cake'},
    {'name': 'Red Velvet Cake',       'category': 'Cake'},
    {'name': 'New York Cheesecake',   'category': 'Cake'},
    {'name': 'Garden Salad Bowl',     'category': 'Vegetar..'},
    {'name': 'Mushroom Risotto',      'category': 'Vegetar..'},
    {'name': 'Falafel Plate',         'category': 'Vegetar..'},
    {'name': 'Classic Lager',         'category': 'Beer'},
    {'name': 'IPA Craft Beer',        'category': 'Beer'},
    {'name': 'Fish and Chips',        'category': 'Others'},
    {'name': 'Club Sandwich',         'category': 'Others'},
    {'name': 'Beef Tacos (3pc)',      'category': 'Others'},
  ];

  List<Map<String, String>> get _searchResults {
    if (_searchQuery.isEmpty) return [];
    final q = _searchQuery.toLowerCase();
    return _allProducts.where((p) =>
    p['name']!.toLowerCase().contains(q) ||
        p['category']!.toLowerCase().contains(q)).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartCountProvider);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: const Color(0xFF0D0D0D),
          elevation: 0,
          floating: true,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              GestureDetector(
                onTap: widget.onProfileTap,
                child: Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2ECC71).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF2ECC71).withValues(alpha: 0.3)),
                  ),
                  child: Center(child: Text(widget.avatarEmoji,
                      style: const TextStyle(fontSize: 20))),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Delivering to', style: TextStyle(color: Colors.white54, fontSize: 11)),
                Row(children: [
                  Flexible(child: Text(widget.userName, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700))),
                  const Icon(Icons.arrow_drop_down, color: Colors.white, size: 18),
                ]),
              ])),
              IconButton(onPressed: () => context.push(AppRoutes.notifications),
                  icon: const Icon(Icons.notifications_none, color: Colors.white, size: 26)),
              Stack(children: [
                IconButton(onPressed: () => context.push(AppRoutes.cart),
                    icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 26)),
                if (cartCount > 0)
                  Positioned(right: 6, top: 6,
                      child: Container(
                        width: 18, height: 18,
                        decoration: const BoxDecoration(color: Color(0xFF2ECC71), shape: BoxShape.circle),
                        child: Center(child: Text('$cartCount',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700))),
                      )),
              ]),
              IconButton(onPressed: widget.onProfileTap,
                  icon: const Icon(Icons.menu, color: Colors.white, size: 26)),
            ]),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(children: [
              Container(
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _searchQuery.isNotEmpty
                      ? const Color(0xFF2ECC71) : const Color(0xFF2C2C2E)),
                ),
                child: Row(children: [
                  const SizedBox(width: 14),
                  const Icon(Icons.search, color: Colors.white38, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'Search your favourite food...',
                      hintStyle: TextStyle(color: Colors.white38, fontSize: 14),
                      border: InputBorder.none, isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  )),
                  if (_searchQuery.isNotEmpty)
                    GestureDetector(
                      onTap: () { _searchController.clear(); setState(() => _searchQuery = ''); },
                      child: const Padding(padding: EdgeInsets.only(right: 12),
                          child: Icon(Icons.close, color: Colors.white38, size: 18)),
                    ),
                ]),
              ),
              if (_searchQuery.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 260),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1E),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF2C2C2E)),
                  ),
                  child: _searchResults.isEmpty
                      ? const Padding(padding: EdgeInsets.all(20),
                      child: Center(child: Text('No results found',
                          style: TextStyle(color: Colors.white38, fontSize: 14))))
                      : ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: _searchResults.length,
                    separatorBuilder: (_, __) => Container(height: 1, color: const Color(0xFF2C2C2E)),
                    itemBuilder: (_, i) {
                      final r   = _searchResults[i];
                      final cat = widget.categories.firstWhere(
                              (c) => c['label'] == r['category'],
                          orElse: () => {'emoji': '🍽️'});
                      return GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                          context.push(AppRoutes.category, extra: r['category']);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(children: [
                            Container(width: 36, height: 36,
                              decoration: BoxDecoration(color: const Color(0xFF2C2C2E), borderRadius: BorderRadius.circular(10)),
                              child: Center(child: Text(cat['emoji']!, style: const TextStyle(fontSize: 18))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(r['name']!, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
                              Text(r['category']!, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                            ])),
                            const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 12),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ]),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 20)),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Special Offers', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const Text('See more...', style: TextStyle(color: Color(0xFF2ECC71), fontSize: 14)),
            ]),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2ECC71), Color(0xFF27AE60)],
                  begin: Alignment.centerLeft, end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(children: [
                Expanded(child: Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('30%', style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900, height: 1.0)),
                      Text('off from\nchicken burger', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, height: 1.3)),
                    ],
                  ),
                )),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Image.asset('assets/images/burger_banner.png', height: 140, fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(Icons.fastfood, color: Colors.white, size: 80)),
                ),
              ]),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),

        const SliverToBoxAdapter(
          child: Padding(padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Categories', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate((_, i) {
              final cat = widget.categories[i];
              return GestureDetector(
                onTap: () => context.push(AppRoutes.category, extra: cat['label']),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    width: 58, height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF2C2C2E)),
                    ),
                    child: Center(child: Text(cat['emoji']!, style: const TextStyle(fontSize: 28))),
                  ),
                  const SizedBox(height: 5),
                  Text(cat['label'] == 'Vegetar..' ? 'Vegetarian' : cat['label']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 11)),
                ]),
              );
            }, childCount: widget.categories.length),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, mainAxisSpacing: 12,
              crossAxisSpacing: 8, childAspectRatio: 0.88,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Weekly Special', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const Text('See all', style: TextStyle(color: Color(0xFF2ECC71), fontSize: 14)),
            ]),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              Expanded(child: _WeeklyCard(imagePath: 'assets/images/salad.png',   fallbackEmoji: '🥗')),
              const SizedBox(width: 14),
              Expanded(child: _WeeklyCard(imagePath: 'assets/images/chicken.png', fallbackEmoji: '🍗')),
            ]),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _WeeklyCard extends StatelessWidget {
  final String imagePath, fallbackEmoji;
  const _WeeklyCard({required this.imagePath, required this.fallbackEmoji});
  @override
  Widget build(BuildContext context) => Container(
    height: 155,
    decoration: BoxDecoration(
      color: const Color(0xFF1C1C1E),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFF2C2C2E)),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(imagePath, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(child: Text(fallbackEmoji, style: const TextStyle(fontSize: 58)))),
    ),
  );
}