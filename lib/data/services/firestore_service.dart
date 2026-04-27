// lib/data/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _users    => _db.collection('users');
  CollectionReference get _products => _db.collection('products');
  CollectionReference get _orders   => _db.collection('orders');
  CollectionReference get _carts    => _db.collection('carts');

  // ── Users ─────────────────────────────────────────────────────
  Future<void> createUser(UserModel user) async {
    await _users.doc(user.uid).set(user.toFirestore());
  }

  Future<UserModel> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) throw Exception('User not found');
    return UserModel.fromFirestore(doc);
  }

  Future<void> updateUser(UserModel user) async {
    await _users.doc(user.uid).update({
      'name':        user.name,
      'email':       user.email,
      'phone':       user.phone,
      'avatarEmoji': user.avatarEmoji,
      'bio':         user.bio,
      'lastLogin':   Timestamp.fromDate(DateTime.now()),
    });
  }

  Stream<UserModel> userStream(String uid) =>
      _users.doc(uid).snapshots().map((doc) => UserModel.fromFirestore(doc));

  // ── Products ──────────────────────────────────────────────────
  Stream<List<ProductModel>> productsStream(String category) async* {
    try {
      await seedProducts();
    } catch (e) {
      print('[FirestoreService] seedProducts skipped: $e');
    }
    yield* _products
        .where('category', isEqualTo: category)
        .where('available', isEqualTo: true)
        .snapshots()
        .map((snap) =>
        snap.docs.map((d) => ProductModel.fromFirestore(d)).toList());
  }

  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      await seedProducts();
    } catch (e) {
      print('[FirestoreService] seedProducts skipped: $e');
    }
    final snap = await _products
        .where('category', isEqualTo: category)
        .where('available', isEqualTo: true)
        .get();
    return snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final snap = await _products.where('available', isEqualTo: true).get();
    final lower = query.toLowerCase();
    return snap.docs
        .map((d) => ProductModel.fromFirestore(d))
        .where((p) =>
    p.name.toLowerCase().contains(lower) ||
        p.category.toLowerCase().contains(lower) ||
        p.description.toLowerCase().contains(lower))
        .toList();
  }

  // ── Cart ──────────────────────────────────────────────────────
  Future<List<CartItemModel>> getCart(String uid) async {
    final doc = await _carts.doc(uid).get();
    if (!doc.exists) return [];
    final data = doc.data() as Map<String, dynamic>;
    return (data['items'] as List<dynamic>? ?? [])
        .map((e) => CartItemModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCart(String uid, List<CartItemModel> items) async {
    await _carts.doc(uid).set({
      'items':     items.map((e) => e.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> clearCart(String uid) async {
    await _carts.doc(uid).set({
      'items': [],
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<CartItemModel>> cartStream(String uid) =>
      _carts.doc(uid).snapshots().map((doc) {
        if (!doc.exists) return [];
        final data = doc.data() as Map<String, dynamic>;
        return (data['items'] as List<dynamic>? ?? [])
            .map((e) => CartItemModel.fromMap(e as Map<String, dynamic>))
            .toList();
      });

  // ── Orders ────────────────────────────────────────────────────
  Future<String> placeOrder(OrderModel order) async {
    final ref = await _orders.add(order.toFirestore());
    return ref.id;
  }

  Stream<List<OrderModel>> ordersStream(String uid) =>
      _orders
          .where('userId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) =>
          snap.docs.map((d) => OrderModel.fromFirestore(d)).toList());

  Future<List<OrderModel>> getOrders(String uid) async {
    final snap = await _orders
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => OrderModel.fromFirestore(d)).toList();
  }

  // ── Seed Products ─────────────────────────────────────────────
  Future<void> seedProducts() async {
    final existing = await _products.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    const chunkSize = 400;
    for (var i = 0; i < _allProducts.length; i += chunkSize) {
      final chunk = _allProducts.sublist(
        i,
        (i + chunkSize) > _allProducts.length ? _allProducts.length : i + chunkSize,
      );
      final batch = _db.batch();
      for (final product in chunk) {
        batch.set(_products.doc(), {
          'name':        product['name'],
          'description': product['description'],
          'price':       product['price'],
          'category':    product['category'],
          'emoji':       product['emoji'],
          'rating':      product['rating'],
          'imageUrl':    product['imageUrl'], // local asset path
          'available':   true,
        });
      }
      await batch.commit();
    }
  }

  static const List<Map<String, dynamic>> _allProducts = [
    // ── Burger (burger_1 to burger_8) ─────────────────────────
    {'name':'Classic Beef Burger',   'description':'Juicy beef patty with lettuce, tomato & cheese', 'price':8.99,  'category':'Burger', 'emoji':'🍔','rating':4.8, 'imageUrl':'assets/images/burger_1.png'},
    {'name':'Chicken Crispy Burger', 'description':'Crispy fried chicken with coleslaw & pickles',   'price':7.99,  'category':'Burger', 'emoji':'🍔','rating':4.6, 'imageUrl':'assets/images/burger_2.png'},
    {'name':'Double Smash Burger',   'description':'Two smashed patties, special sauce, onions',     'price':12.99, 'category':'Burger', 'emoji':'🍔','rating':4.9, 'imageUrl':'assets/images/burger_3.png'},
    {'name':'BBQ Bacon Burger',      'description':'Smoky BBQ sauce, crispy bacon, cheddar cheese',  'price':10.99, 'category':'Burger', 'emoji':'🍔','rating':4.7, 'imageUrl':'assets/images/burger_4.png'},
    {'name':'Mushroom Swiss Burger', 'description':'Sautéed mushrooms, Swiss cheese, garlic aioli',  'price':9.99,  'category':'Burger', 'emoji':'🍔','rating':4.5, 'imageUrl':'assets/images/burger_5.png'},
    {'name':'Veggie Burger',         'description':'Plant-based patty, avocado, fresh veggies',      'price':8.49,  'category':'Burger', 'emoji':'🍔','rating':4.3, 'imageUrl':'assets/images/burger_6.png'},
    {'name':'Spicy Jalapeño Burger', 'description':'Spicy beef, jalapeños, pepper jack cheese',      'price':9.49,  'category':'Burger', 'emoji':'🍔','rating':4.6, 'imageUrl':'assets/images/burger_7.png'},
    {'name':'Tower Burger',          'description':'Triple patty, triple cheese, triple fun',        'price':14.99, 'category':'Burger', 'emoji':'🍔','rating':4.9, 'imageUrl':'assets/images/burger_8.png'},

    // ── Pizza (pizza_1 to pizza_8) ────────────────────────────
    {'name':'Margherita Classic',    'description':'Fresh mozzarella, tomato sauce, basil leaves',   'price':10.99, 'category':'Pizza',  'emoji':'🍕','rating':4.7, 'imageUrl':'assets/images/pizza_1.png'},
    {'name':'Pepperoni Feast',       'description':'Loaded with pepperoni, mozzarella, tomato',      'price':12.99, 'category':'Pizza',  'emoji':'🍕','rating':4.9, 'imageUrl':'assets/images/pizza_2.png'},
    {'name':'BBQ Chicken Pizza',     'description':'Grilled chicken, BBQ sauce, red onion',          'price':13.99, 'category':'Pizza',  'emoji':'🍕','rating':4.8, 'imageUrl':'assets/images/pizza_3.png'},
    {'name':'Four Cheese Pizza',     'description':'Mozzarella, cheddar, parmesan, gorgonzola',      'price':14.99, 'category':'Pizza',  'emoji':'🍕','rating':4.6, 'imageUrl':'assets/images/pizza_4.png'},
    {'name':'Veggie Supreme',        'description':'Bell peppers, olives, mushrooms, onions',        'price':11.99, 'category':'Pizza',  'emoji':'🍕','rating':4.4, 'imageUrl':'assets/images/pizza_5.png'},
    {'name':'Spicy Meat Lovers',     'description':'Beef, salami, bacon, jalapeños',                 'price':15.99, 'category':'Pizza',  'emoji':'🍕','rating':4.8, 'imageUrl':'assets/images/pizza_6.png'},
    {'name':'Hawaiian Pizza',        'description':'Ham, pineapple, mozzarella, tomato sauce',       'price':11.49, 'category':'Pizza',  'emoji':'🍕','rating':4.2, 'imageUrl':'assets/images/pizza_7.png'},
    {'name':'Truffle Mushroom Pizza','description':'Truffle oil, wild mushrooms, fresh herbs',        'price':16.99, 'category':'Pizza',  'emoji':'🍕','rating':4.7, 'imageUrl':'assets/images/pizza_8.png'},

    // ── Noodles (noodle_1 to noodle_8) ───────────────────────
    {'name':'Pad Thai',              'description':'Rice noodles, shrimp, peanuts, tamarind sauce',  'price':9.99,  'category':'Noodles','emoji':'🍜','rating':4.7, 'imageUrl':'assets/images/noodle_1.png'},
    {'name':'Beef Ramen',            'description':'Rich broth, tender beef slices, soft boiled egg','price':11.99, 'category':'Noodles','emoji':'🍜','rating':4.8, 'imageUrl':'assets/images/noodle_2.png'},
    {'name':'Singapore Noodles',     'description':'Curry-spiced rice noodles, shrimp, vegetables',  'price':10.99, 'category':'Noodles','emoji':'🍜','rating':4.5, 'imageUrl':'assets/images/noodle_3.jpeg'},
    {'name':'Chicken Udon',          'description':'Thick udon noodles, grilled chicken, miso broth','price':12.99, 'category':'Noodles','emoji':'🍜','rating':4.6, 'imageUrl':'assets/images/noodle_4.jpg'},
    {'name':'Laksa Noodle Soup',     'description':'Coconut curry soup, rice noodles, prawns',       'price':13.99, 'category':'Noodles','emoji':'🍜','rating':4.8, 'imageUrl':'assets/images/noodle_5.jpeg'},
    {'name':'Spicy Sichuan Noodles', 'description':'Dan dan noodles with chili oil and minced pork', 'price':10.49, 'category':'Noodles','emoji':'🍜','rating':4.7, 'imageUrl':'assets/images/noodle_6.jpg'},
    {'name':'Lo Mein Special',       'description':'Egg noodles, mixed vegetables, soy sauce',       'price':8.99,  'category':'Noodles','emoji':'🍜','rating':4.4, 'imageUrl':'assets/images/noodle_7.jpg'},
    {'name':'Stir Fry Egg Noodles',  'description':'Wok-tossed noodles with veggies and oyster sauce','price':9.49, 'category':'Noodles','emoji':'🍜','rating':4.3, 'imageUrl':'assets/images/noodle_8.jpg'},

    // ── Chicken (chicken_1 to chicken_3, then reuse) ──────────
    {'name':'Fried Chicken Bucket',  'description':'8 pieces crispy fried chicken, classic recipe',  'price':18.99, 'category':'Chicken','emoji':'🍗','rating':4.8, 'imageUrl':'assets/images/chicken_1.png'},
    {'name':'Grilled Chicken',       'description':'Herb marinated grilled chicken breast',           'price':11.99, 'category':'Chicken','emoji':'🍗','rating':4.6, 'imageUrl':'assets/images/chicken_2.png'},
    {'name':'Chicken Wings (12pc)',  'description':'Buffalo or BBQ wings with dipping sauce',         'price':14.99, 'category':'Chicken','emoji':'🍗','rating':4.9, 'imageUrl':'assets/images/chicken_3.png'},
    {'name':'Chicken Tikka',         'description':'Tandoori spiced chicken, mint chutney',           'price':12.99, 'category':'Chicken','emoji':'🍗','rating':4.7, 'imageUrl':'assets/images/chicken_1.png'},
    {'name':'Nashville Hot Chicken', 'description':'Super spicy fried chicken, coleslaw on the side','price':13.99, 'category':'Chicken','emoji':'🍗','rating':4.8, 'imageUrl':'assets/images/chicken_2.png'},
    {'name':'Popcorn Chicken',       'description':'Bite-size crispy chicken with honey mustard',     'price':7.99,  'category':'Chicken','emoji':'🍗','rating':4.5, 'imageUrl':'assets/images/chicken_3.png'},
    {'name':'Chicken Shawarma',      'description':'Spiced chicken wrap with garlic sauce and pickles','price':9.99, 'category':'Chicken','emoji':'🍗','rating':4.7, 'imageUrl':'assets/images/chicken_1.png'},
    {'name':'Chicken Parmesan',      'description':'Breaded chicken, marinara sauce, mozzarella',     'price':14.99, 'category':'Chicken','emoji':'🍗','rating':4.6, 'imageUrl':'assets/images/chicken_2.png'},

    // ── Cake (using s3-s6 + salad as placeholders) ────────────
    {'name':'Chocolate Lava Cake',   'description':'Warm chocolate cake with gooey molten center',   'price':6.99,  'category':'Cake',   'emoji':'🎂','rating':4.9, 'imageUrl':'assets/images/s3.png'},
    {'name':'Red Velvet Cake',       'description':'Classic red velvet with cream cheese frosting',   'price':5.99,  'category':'Cake',   'emoji':'🎂','rating':4.8, 'imageUrl':'assets/images/s4.png'},
    {'name':'New York Cheesecake',   'description':'Creamy cheesecake with graham cracker crust',     'price':6.49,  'category':'Cake',   'emoji':'🎂','rating':4.7, 'imageUrl':'assets/images/s5.png'},
    {'name':'Tiramisu',              'description':'Espresso soaked ladyfingers, mascarpone cream',   'price':7.49,  'category':'Cake',   'emoji':'🎂','rating':4.8, 'imageUrl':'assets/images/s6.png'},
    {'name':'Brownie Sundae',        'description':'Warm fudge brownie, vanilla ice cream, caramel',  'price':7.99,  'category':'Cake',   'emoji':'🎂','rating':4.9, 'imageUrl':'assets/images/s3.png'},
    {'name':'Mango Mousse Cake',     'description':'Light mango mousse, fresh mango topping',         'price':6.99,  'category':'Cake',   'emoji':'🎂','rating':4.7, 'imageUrl':'assets/images/s4.png'},
    {'name':'Strawberry Shortcake',  'description':'Fresh strawberries, whipped cream, sponge cake',  'price':5.49,  'category':'Cake',   'emoji':'🎂','rating':4.6, 'imageUrl':'assets/images/s5.png'},
    {'name':'Carrot Cake',           'description':'Moist carrot cake with walnut cream cheese icing','price':5.99,  'category':'Cake',   'emoji':'🎂','rating':4.5, 'imageUrl':'assets/images/s6.png'},

    // ── Beer (using s3-s6 as placeholders) ────────────────────
    {'name':'Classic Lager',         'description':'Crisp, refreshing lager, light and smooth',       'price':4.99,  'category':'Beer',   'emoji':'🍺','rating':4.5, 'imageUrl':'assets/images/s3.png'},
    {'name':'IPA Craft Beer',        'description':'Hoppy India pale ale with citrus notes',          'price':6.99,  'category':'Beer',   'emoji':'🍺','rating':4.7, 'imageUrl':'assets/images/s4.png'},
    {'name':'Dark Stout',            'description':'Rich roasted malt stout, coffee and chocolate',   'price':6.49,  'category':'Beer',   'emoji':'🍺','rating':4.6, 'imageUrl':'assets/images/s5.png'},
    {'name':'Wheat Beer',            'description':'Cloudy wheat beer with hints of banana and clove','price':5.99,  'category':'Beer',   'emoji':'🍺','rating':4.4, 'imageUrl':'assets/images/s6.png'},
    {'name':'Belgian Tripel',        'description':'Strong golden ale with fruity yeast character',   'price':8.99,  'category':'Beer',   'emoji':'🍺','rating':4.7, 'imageUrl':'assets/images/s3.png'},
    {'name':'Pale Ale',              'description':'Balanced pale ale, floral and slightly bitter',   'price':5.49,  'category':'Beer',   'emoji':'🍺','rating':4.5, 'imageUrl':'assets/images/s4.png'},
    {'name':'Sour Beer',             'description':'Tart and fruity wild fermented sour ale',         'price':7.49,  'category':'Beer',   'emoji':'🍺','rating':4.3, 'imageUrl':'assets/images/s5.png'},
    {'name':'Non-Alcoholic Beer',    'description':'Full flavour craft beer, zero alcohol',           'price':4.49,  'category':'Beer',   'emoji':'🍺','rating':4.2, 'imageUrl':'assets/images/s6.png'},

    // ── Vegetarian (using salad.png + s3-s6) ──────────────────
    {'name':'Garden Salad Bowl',     'description':'Mixed greens, cherry tomatoes, cucumber, feta',   'price':7.99,  'category':'Vegetar..','emoji':'🥗','rating':4.5, 'imageUrl':'assets/images/salad.png'},
    {'name':'Mushroom Risotto',      'description':'Creamy arborio rice, wild mushrooms, parmesan',   'price':13.99, 'category':'Vegetar..','emoji':'🥗','rating':4.8, 'imageUrl':'assets/images/s3.png'},
    {'name':'Falafel Plate',         'description':'Crispy falafel, hummus, pita, tabbouleh',         'price':10.99, 'category':'Vegetar..','emoji':'🥗','rating':4.7, 'imageUrl':'assets/images/s4.png'},
    {'name':'Veggie Buddha Bowl',    'description':'Quinoa, roasted veggies, tahini dressing',        'price':11.99, 'category':'Vegetar..','emoji':'🥗','rating':4.6, 'imageUrl':'assets/images/s5.png'},
    {'name':'Avocado Toast',         'description':'Sourdough, smashed avocado, poached egg, chili',  'price':8.99,  'category':'Vegetar..','emoji':'🥗','rating':4.6, 'imageUrl':'assets/images/s6.png'},
    {'name':'Paneer Tikka',          'description':'Marinated cottage cheese, tandoori spices',       'price':11.99, 'category':'Vegetar..','emoji':'🥗','rating':4.7, 'imageUrl':'assets/images/salad.png'},
    {'name':'Caprese Salad',         'description':'Fresh mozzarella, tomatoes, basil, balsamic',     'price':9.49,  'category':'Vegetar..','emoji':'🥗','rating':4.5, 'imageUrl':'assets/images/s3.png'},
    {'name':'Stuffed Bell Peppers',  'description':'Rice, black beans, corn, cheese stuffed peppers', 'price':10.49, 'category':'Vegetar..','emoji':'🥗','rating':4.4, 'imageUrl':'assets/images/s4.png'},

    // ── Others (using s3-s6) ───────────────────────────────────
    {'name':'Fish and Chips',        'description':'Beer battered fish, thick cut chips, tartar sauce','price':12.99,'category':'Others', 'emoji':'🥪','rating':4.6, 'imageUrl':'assets/images/s3.png'},
    {'name':'Club Sandwich',         'description':'Triple decker, turkey, bacon, lettuce, tomato',   'price':9.99,  'category':'Others', 'emoji':'🥪','rating':4.5, 'imageUrl':'assets/images/s4.png'},
    {'name':'Loaded Nachos',         'description':'Tortilla chips, cheese sauce, jalapeños, salsa',  'price':8.99,  'category':'Others', 'emoji':'🥪','rating':4.7, 'imageUrl':'assets/images/s5.png'},
    {'name':'Beef Tacos (3pc)',      'description':'Soft corn tortillas, seasoned beef, fresh pico',   'price':10.99, 'category':'Others', 'emoji':'🥪','rating':4.8, 'imageUrl':'assets/images/s6.png'},
    {'name':'Mac and Cheese',        'description':'Creamy baked mac and cheese with crispy breadcrumb','price':8.49,'category':'Others', 'emoji':'🥪','rating':4.7, 'imageUrl':'assets/images/s3.png'},
    {'name':'Pulled Pork Wrap',      'description':'Slow-cooked pulled pork, slaw, BBQ sauce',        'price':11.49, 'category':'Others', 'emoji':'🥪','rating':4.6, 'imageUrl':'assets/images/s4.png'},
    {'name':'Onion Rings',           'description':'Thick cut, beer battered onion rings, ranch dip', 'price':5.99,  'category':'Others', 'emoji':'🥪','rating':4.4, 'imageUrl':'assets/images/s5.png'},
    {'name':'Hot Dog Special',       'description':'Beef frankfurter, mustard, ketchup, fried onions','price':6.99,  'category':'Others', 'emoji':'🥪','rating':4.3, 'imageUrl':'assets/images/s6.png'},
  ];
}

// ── Provider ──────────────────────────────────────────────────────────────────
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});