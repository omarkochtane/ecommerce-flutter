import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/database_helper.dart';
import 'auth_provider.dart';

/// Shopping cart of the signed-in user, stored in the local SQLite database.
class CartProvider extends ChangeNotifier {
  final DatabaseHelper _db;
  CartProvider(this._db);

  int? _userId;
  List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  bool get canUseCart => _userId != null;
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);
  double get total => _items.fold(0.0, (sum, i) => sum + i.subtotal);

  /// Called by ChangeNotifierProxyProvider whenever the auth state changes.
  void updateAuth(AuthProvider auth) {
    final newId = auth.user?.id;
    if (newId == _userId) return;
    _userId = newId;
    if (newId == null) {
      _items = [];
      notifyListeners();
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final id = _userId;
    if (id == null) return;
    _items = await _db.getCart(id);
    notifyListeners();
  }

  Future<void> addProduct(Product product, {int quantity = 1}) async {
    final id = _userId;
    if (id == null) return;
    final existing = await _db.getItem(id, product.id);
    if (existing != null) {
      await _db.updateQuantity(id, product.id, existing.quantity + quantity);
    } else {
      await _db.insert(CartItem(
        userId: id,
        productId: product.id,
        title: product.title,
        price: product.price,
        image: product.mainImage,
        quantity: quantity,
      ));
    }
    await _load();
  }

  Future<void> setQuantity(int productId, int quantity) async {
    final id = _userId;
    if (id == null) return;
    if (quantity <= 0) {
      await _db.delete(id, productId);
    } else {
      await _db.updateQuantity(id, productId, quantity);
    }
    await _load();
  }

  Future<void> remove(int productId) async {
    final id = _userId;
    if (id == null) return;
    await _db.delete(id, productId);
    await _load();
  }

  Future<void> clear() async {
    final id = _userId;
    if (id == null) return;
    await _db.clear(id);
    await _load();
  }
}
