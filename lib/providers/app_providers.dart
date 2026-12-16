import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../core/config/app_config.dart';
import '../core/constants/catalog_data.dart';
import '../models/app_user.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/local_auth_service.dart';

// Core
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromDotEnv();
});

final demoModeProvider = Provider<bool>((ref) {
  // evaluate directly from dotenv-loaded config passed in via override in main
  final config = ref.watch(appConfigProvider);
  return !config.hasSupabase;
});

// ---------- Catalog ----------
final catalogProvider = Provider<List<Product>>((ref) => CatalogData.products);

final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');

final filteredProductsProvider = Provider<List<Product>>((ref) {
  final q = ref.watch(searchQueryProvider);
  final cat = ref.watch(selectedCategoryProvider);
  var list = CatalogData.byCategory(cat);
  if (q.trim().isNotEmpty) {
    final lower = q.toLowerCase();
    list = list.where((p) => p.name.toLowerCase().contains(lower) || p.category.toLowerCase().contains(lower)).toList();
  }
  return list;
});

final featuredProductsProvider = Provider<List<Product>>((ref) {
  return ref.watch(catalogProvider).where((p) => p.featured).toList();
});

final popularProductsProvider = Provider<List<Product>>((ref) {
  return ref.watch(catalogProvider).where((p) => p.popular).toList();
});

final productByIdProvider = Provider.family<Product?, String>((ref, id) => CatalogData.byId(id));

// ---------- Favorites ----------
class FavoritesNotifier extends StateNotifier<Set<String>> {
  static const _key = 'favorites';
  final SharedPreferences prefs;
  FavoritesNotifier(this.prefs) : super(_load(prefs));

  static Set<String> _load(SharedPreferences prefs) {
    final list = prefs.getStringList(_key);
    return list?.toSet() ?? <String>{};
  }

  Future<void> toggle(String productId) async {
    final next = {...state};
    if (next.contains(productId)) {
      next.remove(productId);
    } else {
      next.add(productId);
    }
    state = next;
    await prefs.setStringList(_key, next.toList());
  }

  bool isFav(String id) => state.contains(id);
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier(ref.watch(sharedPreferencesProvider));
});

final favoriteProductsProvider = Provider<List<Product>>((ref) {
  final favs = ref.watch(favoritesProvider);
  return ref.watch(catalogProvider).where((p) => favs.contains(p.id)).toList();
});

// ---------- Cart ----------
class CartNotifier extends StateNotifier<List<CartItem>> {
  static const _key = 'cart';
  final SharedPreferences prefs;
  CartNotifier(this.prefs) : super(_load(prefs));

  static List<CartItem> _load(SharedPreferences prefs) {
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map((m) {
      final product = CatalogData.byId(m['productId'] as String);
      if (product == null) return null;
      return CartItem(product: product, quantity: m['quantity'] as int);
    }).whereType<CartItem>().toList();
  }

  Future<void> _persist() async {
    final data = state.map((e) => {'productId': e.product.id, 'quantity': e.quantity}).toList();
    await prefs.setString(_key, jsonEncode(data));
  }

  Future<void> add(Product product, {int qty = 1}) async {
    final idx = state.indexWhere((e) => e.product.id == product.id);
    if (idx >= 0) {
      final updated = [...state];
      updated[idx] = updated[idx].copyWith(quantity: updated[idx].quantity + qty);
      state = updated;
    } else {
      state = [...state, CartItem(product: product, quantity: qty)];
    }
    await _persist();
  }

  Future<void> remove(String productId) async {
    state = state.where((e) => e.product.id != productId).toList();
    await _persist();
  }

  Future<void> increment(String productId) async {
    state = state.map((e) => e.product.id == productId ? e.copyWith(quantity: e.quantity + 1) : e).toList();
    await _persist();
  }

  Future<void> decrement(String productId) async {
    final item = state.firstWhere((e) => e.product.id == productId, orElse: () => CartItem(product: CatalogData.products.first, quantity: -1));
    if (item.quantity <= 1) {
      await remove(productId);
      return;
    }
    state = state.map((e) => e.product.id == productId ? e.copyWith(quantity: e.quantity - 1) : e).toList();
    await _persist();
  }

  Future<void> clear() async {
    state = [];
    await _persist();
  }

  int get subtotal => state.fold(0, (s, e) => s + e.lineTotal);
  int countFor(String productId) => state.where((e) => e.product.id == productId).fold(0, (s, e) => s + e.quantity);
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier(ref.watch(sharedPreferencesProvider));
});

final cartSubtotalProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (s, e) => s + e.lineTotal);
});

final cartCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (s, e) => s + e.quantity);
});

// ---------- Auth ----------
class AuthNotifier extends StateNotifier<AppUser?> {
  final Ref ref;
  AuthNotifier(this.ref) : super(null) {
    _init();
  }

  void _init() {
    if (ref.read(demoModeProvider)) {
      final svc = LocalAuthService(ref.read(sharedPreferencesProvider));
      state = svc.currentUser();
    } else {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        state = AppUser(
          id: user.id,
          fullName: (user.userMetadata?['full_name'] as String?) ?? 'MyShop User',
          email: user.email ?? '',
        );
      }
    }
  }

  Future<void> signUp({required String name, required String email, required String password}) async {
    if (ref.read(demoModeProvider)) {
      final svc = LocalAuthService(ref.read(sharedPreferencesProvider));
      state = await svc.signUp(name: name, email: email, password: password);
    } else {
      final res = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );
      final user = res.user;
      if (user == null) throw Exception('Sign up failed.');
      // Try to create profile row (ignore if already handled by trigger)
      try {
        await Supabase.instance.client.from('profiles').upsert({
          'id': user.id,
          'full_name': name,
          'email': email,
        });
      } catch (_) {}
      state = AppUser(id: user.id, fullName: name, email: email);
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    if (ref.read(demoModeProvider)) {
      final svc = LocalAuthService(ref.read(sharedPreferencesProvider));
      state = await svc.signIn(email: email, password: password);
    } else {
      final res = await Supabase.instance.client.auth.signInWithPassword(email: email, password: password);
      final user = res.user;
      if (user == null) throw Exception('Login failed.');
      state = AppUser(
        id: user.id,
        fullName: (user.userMetadata?['full_name'] as String?) ?? 'MyShop User',
        email: user.email ?? email,
      );
    }
  }

  Future<void> signOut() async {
    if (ref.read(demoModeProvider)) {
      final svc = LocalAuthService(ref.read(sharedPreferencesProvider));
      await svc.signOut();
    } else {
      await Supabase.instance.client.auth.signOut();
    }
    state = null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AppUser?>((ref) => AuthNotifier(ref));

// ---------- Orders ----------
class OrderItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final int quantity;
  final int unitPrice;
  const OrderItemModel({required this.productId, required this.name, required this.imageUrl, required this.quantity, required this.unitPrice});
  int get lineTotal => quantity * unitPrice;
}

class OrderModel {
  final String id;
  final String userId;
  final int totalAmount;
  final String status;
  final String deliveryAddress;
  final String phone;
  final DateTime createdAt;
  final List<OrderItemModel> items;
  const OrderModel({required this.id, required this.userId, required this.totalAmount, required this.status, required this.deliveryAddress, required this.phone, required this.createdAt, this.items = const []});
}

class OrdersNotifier extends StateNotifier<List<OrderModel>> {
  static const _key = 'demo_orders';
  final Ref ref;
  OrdersNotifier(this.ref) : super([]) {
    _load();
  }

  Future<void> _load() async {
    final user = ref.read(authProvider);
    if (user == null) { state = []; return; }
    if (ref.read(demoModeProvider)) {
      final prefs = ref.read(sharedPreferencesProvider);
      final raw = prefs.getString(_key);
      if (raw == null) { state = []; return; }
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      final mine = list.where((m) => m['user_id'] == user.id).map(_fromMap).toList();
      mine.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      state = mine;
    } else {
      await refresh();
    }
  }

  static OrderModel _fromMap(Map<String, dynamic> m) {
        final rawItems = (m['items'] as List?) ?? const [];
    final items = rawItems.whereType<Map>().map((raw) {
      final i = Map<String, dynamic>.from(raw);
      return OrderItemModel(
        productId: (i['product_id'] ?? '').toString(),
        name: (i['name'] as String?) ?? 'Product',
        imageUrl: (i['image_url'] as String?) ?? '',
        quantity: (i['quantity'] as num?)?.toInt() ?? 1,
        unitPrice: (i['unit_price'] as num?)?.round() ?? 0,
      );
    }).toList();
    return OrderModel(
      id: m['id'].toString(),
      userId: m['user_id'].toString(),
      totalAmount: (m['total_amount'] as num).round(),
      status: m['status'] as String,
      deliveryAddress: m['delivery_address'] as String,
      phone: m['phone'] as String,
      createdAt: DateTime.parse(m['created_at'] as String),
      items: items,
    );
  }

  Future<void> refresh() async {
    final user = ref.read(authProvider);
    if (user == null) { state = []; return; }
    if (ref.read(demoModeProvider)) { await _load(); return; }
    try {
      final data = await Supabase.instance.client
          .from('orders')
          .select('*, order_items(*)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      final list = (data as List).cast<Map<String, dynamic>>().map((m) {
            final rawItems = (m['order_items'] as List?) ?? const [];
    final items = rawItems.whereType<Map>().map((raw) {
      final i = Map<String, dynamic>.from(raw);
      return OrderItemModel(
        productId: (i['product_id'] ?? '').toString(),
        name: (i['name'] as String?) ?? 'Product',
        imageUrl: (i['image_url'] as String?) ?? '',
        quantity: (i['quantity'] as num?)?.toInt() ?? 1,
        unitPrice: (i['unit_price'] as num?)?.round() ?? 0,
      );
    }).toList();
        return OrderModel(
          id: m['id'].toString(),
          userId: m['user_id'].toString(),
          totalAmount: (m['total_amount'] as num).round(),
          status: m['status'] as String,
          deliveryAddress: m['delivery_address'] as String,
          phone: m['phone'] as String,
          createdAt: DateTime.parse(m['created_at'] as String),
          items: items,
        );
      }).toList();
      state = list;
    } catch (_) {
      // keep existing state on failure
    }
  }

  Future<OrderModel> placeOrder({required String address, required String phone, required List<CartItem> items, required int total}) async {
    final user = ref.read(authProvider);
    if (user == null) throw Exception('You must be logged in to place an order.');
    if (ref.read(demoModeProvider)) {
      final prefs = ref.read(sharedPreferencesProvider);
      final raw = prefs.getString(_key);
      final list = raw == null ? <Map<String, dynamic>>[] : (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      final order = {
        'id': const Uuid().v4(),
        'user_id': user.id,
        'total_amount': total,
        'status': 'Pending',
        'delivery_address': address,
        'phone': phone,
        'created_at': DateTime.now().toIso8601String(),
        'items': items.map((e) => {
          'product_id': e.product.id,
          'name': e.product.name,
          'image_url': e.product.imageUrl,
          'quantity': e.quantity,
          'unit_price': e.product.price,
        }).toList(),
      };
      list.add(order);
      await prefs.setString(_key, jsonEncode(list));
      final model = _fromMap(order);
      state = [model, ...state];
      return model;
    } else {
      final inserted = await Supabase.instance.client.from('orders').insert({
        'user_id': user.id,
        'total_amount': total,
        'status': 'Pending',
        'delivery_address': address,
        'phone': phone,
      }).select().single();
      final orderId = inserted['id'].toString();
      final rows = items.map((e) => {
        'order_id': orderId,
        'product_id': null,
        'quantity': e.quantity,
        'unit_price': e.product.price,
      }).toList();
      await Supabase.instance.client.from('order_items').insert(rows);
      final model = OrderModel(
        id: orderId,
        userId: user.id,
        totalAmount: total,
        status: 'Pending',
        deliveryAddress: address,
        phone: phone,
        createdAt: DateTime.parse(inserted['created_at'] as String),
        items: items.map((e) => OrderItemModel(productId: e.product.id, name: e.product.name, imageUrl: e.product.imageUrl, quantity: e.quantity, unitPrice: e.product.price)).toList(),
      );
      state = [model, ...state];
      return model;
    }
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<OrderModel>>((ref) => OrdersNotifier(ref));








