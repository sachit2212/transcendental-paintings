import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_client.dart';

class AppState extends ChangeNotifier {
  final ApiClient api;

  AppState({ApiClient? client}) : api = client ?? ApiClient();

  bool loading = false;
  String? error;
  Map<String, dynamic> health = {};

  List<Product> publicProducts = [];
  List<BlogPost> publishedBlogs = [];
  String activeCollection = 'All';
  String searchQuery = '';

  final List<CartItem> cart = [];

  // CMS State
  bool get cmsAuthenticated => api.cmsToken.isNotEmpty;
  List<Product> cmsProducts = [];
  List<Customer> cmsCustomers = [];
  List<SupportTicket> cmsTickets = [];
  List<OrderRecord> cmsOrders = [];
  List<SpecialOrder> cmsSpecialOrders = [];
  List<BlogPost> cmsBlogs = [];

  Future<void> bootstrap() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        api.getHealth(),
        api.listPublicProducts(),
        api.listPublishedBlogs(),
      ]);
      health = results[0] as Map<String, dynamic>;
      publicProducts = results[1] as List<Product>;
      publishedBlogs = results[2] as List<BlogPost>;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshPublicCatalog() async {
    publicProducts = await api.listPublicProducts();
    notifyListeners();
  }

  List<String> get collections {
    final set = <String>{'All'};
    for (final p in publicProducts) {
      if (p.collection.isNotEmpty) set.add(p.collection);
    }
    return set.toList();
  }

  List<Product> get filteredProducts {
    return publicProducts.where((p) {
      if (activeCollection != 'All' && p.collection != activeCollection) return false;
      if (searchQuery.trim().isNotEmpty) {
        final q = searchQuery.toLowerCase();
        return p.title.toLowerCase().contains(q) ||
            p.collection.toLowerCase().contains(q) ||
            p.medium.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  void setFilter({String? collection, String? search}) {
    if (collection != null) activeCollection = collection;
    if (search != null) searchQuery = search;
    notifyListeners();
  }

  int get cartCount => cart.fold(0, (sum, item) => sum + item.quantity);
  double get cartSubtotal => cart.fold(0.0, (sum, item) => sum + item.lineTotal);
  double get cartShipping => cart.isEmpty || cartSubtotal >= 999 ? 0.0 : 79.0;
  double get cartTotal => cartSubtotal + cartShipping;

  void addToCart(Product product, {int qty = 1}) {
    final idx = cart.indexWhere((c) => c.product.id == product.id);
    if (idx >= 0) {
      cart[idx].quantity += qty;
    } else {
      cart.add(CartItem(product: product, quantity: qty));
    }
    notifyListeners();
  }

  void updateCartQty(String productId, int qty) {
    final idx = cart.indexWhere((c) => c.product.id == productId);
    if (idx >= 0) {
      if (qty <= 0) {
        cart.removeAt(idx);
      } else {
        cart[idx].quantity = qty;
      }
      notifyListeners();
    }
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  Future<void> loginCMS(String password) async {
    await api.cmsLogin(password);
    await refreshCMSData();
  }

  void logoutCMS() {
    api.cmsToken = '';
    cmsProducts = [];
    cmsCustomers = [];
    cmsTickets = [];
    cmsOrders = [];
    cmsSpecialOrders = [];
    cmsBlogs = [];
    notifyListeners();
  }

  Future<void> refreshCMSData() async {
    if (!cmsAuthenticated) return;
    final res = await Future.wait([
      api.cmsListProducts(),
      api.cmsListCustomers(),
      api.cmsListTickets(),
      api.cmsListOrders(),
      api.cmsListSpecialOrders(),
      api.cmsListBlogs(),
    ]);
    cmsProducts = res[0] as List<Product>;
    cmsCustomers = res[1] as List<Customer>;
    cmsTickets = res[2] as List<SupportTicket>;
    cmsOrders = res[3] as List<OrderRecord>;
    cmsSpecialOrders = res[4] as List<SpecialOrder>;
    cmsBlogs = res[5] as List<BlogPost>;
    await refreshPublicCatalog();
    publishedBlogs = await api.listPublishedBlogs();
    notifyListeners();
  }
}
