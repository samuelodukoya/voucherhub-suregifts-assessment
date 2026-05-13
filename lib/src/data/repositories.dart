import '../core/api/api_exception.dart';
import '../core/api/voucherhub_api.dart';
import '../core/storage/session_store.dart';
import 'models.dart';

bool _endpointUnavailable(AppException error) {
  return error.statusCode == 404 || error.statusCode == 405;
}

class AuthRepository {
  AuthRepository({
    required VoucherHubApi api,
    required SessionStore sessionStore,
  }) : _api = api,
       _sessionStore = sessionStore;

  final VoucherHubApi _api;
  final SessionStore _sessionStore;

  Future<AuthSession?> restoreSession() async {
    final session = await _sessionStore.read();
    if (session == null) return null;
    if (session.isExpired) {
      await _sessionStore.clear();
      return null;
    }
    return session;
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final session = await _api.login(email: email, password: password);
    await _sessionStore.save(session);
    return session;
  }

  Future<void> logout() => _sessionStore.clear();
}

class ProductRepository {
  ProductRepository({required VoucherHubApi api}) : _api = api;

  final VoucherHubApi _api;

  Future<List<SuregiftsProduct>> getProducts() => _api.getProducts(limit: 100);

  Future<SuregiftsProduct> getProduct(String code) => _api.getProduct(code);
}

class CartRepository {
  CartRepository({required VoucherHubApi api}) : _api = api;

  final VoucherHubApi _api;

  Future<Cart> getCart() => _api.getCart();

  Future<CartTotal> getTotal() async {
    try {
      return await _api.calculateCheckoutTotal();
    } on AppException catch (error) {
      if (!_endpointUnavailable(error)) rethrow;
      return _api.getCartTotal();
    }
  }

  Future<Cart> addItem({
    required String productCode,
    required double amount,
    required int quantity,
  }) {
    return _api.addCartItem(
      productCode: productCode,
      amount: amount,
      quantity: quantity,
    );
  }

  Future<Cart> updateItem({
    required int cartItemId,
    required int quantity,
    double? amount,
  }) {
    return _api.updateCartItem(
      cartItemId: cartItemId,
      quantity: quantity,
      amount: amount,
    );
  }

  Future<Cart> removeItem(int cartItemId) => _api.removeCartItem(cartItemId);

  Future<Cart> clearCart(Cart cart) async {
    try {
      return await _api.clearCart();
    } on AppException catch (error) {
      if (!_endpointUnavailable(error)) rethrow;
    }

    var latest = cart;
    for (final item in cart.items) {
      latest = await _api.removeCartItem(item.id);
    }
    return latest;
  }
}

class CheckoutRepository {
  CheckoutRepository({required VoucherHubApi api}) : _api = api;

  final VoucherHubApi _api;

  Future<CartTotal> calculateTotal() async {
    try {
      return await _api.calculateCheckoutTotal();
    } on AppException catch (error) {
      if (!_endpointUnavailable(error)) rethrow;
      return _api.getCartTotal();
    }
  }

  Future<CheckoutResult> checkout() => _api.checkout();
}

class VoucherRepository {
  VoucherRepository({required VoucherHubApi api}) : _api = api;

  final VoucherHubApi _api;

  Future<List<Voucher>> getVouchers() => _api.getVouchers();

  Future<Voucher> getVoucher(int id) => _api.getVoucher(id);
}

class OrderRepository {
  OrderRepository({required VoucherHubApi api}) : _api = api;

  final VoucherHubApi _api;

  Future<List<OrderRecord>> getOrders() async {
    try {
      final orders = await _api.getOrders();
      if (orders.isNotEmpty) return orders;
    } on AppException catch (error) {
      if (!_endpointUnavailable(error)) rethrow;
    }
    return _deriveOrders();
  }

  Future<OrderRecord> getOrder(int orderId) async {
    try {
      final order = await _api.getOrder(orderId);
      if (order.orderId != 0) return order;
    } on AppException catch (error) {
      if (!_endpointUnavailable(error)) rethrow;
    }

    final orders = await _deriveOrders();
    for (final order in orders) {
      if (order.orderId == orderId) return order;
    }
    throw const AppException(
      message: 'Order could not be found.',
      statusCode: 404,
    );
  }

  Future<List<VoucherOperation>> getVoucherOperations(Voucher voucher) async {
    try {
      final operations = await _api.getVoucherOperations(voucher.id);
      if (operations.isNotEmpty) return operations;
    } on AppException catch (error) {
      if (!_endpointUnavailable(error)) rethrow;
    }
    return voucher.derivedOperations;
  }

  Future<List<OrderRecord>> _deriveOrders() async {
    final vouchers = await _api.getVouchers();
    final grouped = <int, List<Voucher>>{};
    for (final voucher in vouchers) {
      grouped.putIfAbsent(voucher.orderId, () => []).add(voucher);
    }
    final orders =
        grouped.entries
            .map((entry) => OrderRecord.fromVouchers(entry.key, entry.value))
            .toList()
          ..sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));
    return orders;
  }
}
