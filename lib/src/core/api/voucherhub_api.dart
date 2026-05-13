import 'package:dio/dio.dart';

import '../../data/models.dart';
import '../storage/session_store.dart';
import 'api_exception.dart';
import 'session_expired_bus.dart';

class VoucherHubApi {
  VoucherHubApi({
    required SessionStore sessionStore,
    required SessionExpiredBus sessionExpiredBus,
    Dio? dio,
  }) : _sessionStore = sessionStore,
       _sessionExpiredBus = sessionExpiredBus,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: const Duration(seconds: 20),
               receiveTimeout: const Duration(seconds: 25),
               sendTimeout: const Duration(seconds: 20),
               contentType: Headers.jsonContentType,
               responseType: ResponseType.json,
               validateStatus: (status) => status != null && status < 500,
             ),
           ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _sessionStore.readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  static const baseUrl = 'https://assessment.suregifts.com.ng';

  final Dio _dio;
  final SessionStore _sessionStore;
  final SessionExpiredBus _sessionExpiredBus;

  Future<AuthSession> login({required String email, required String password}) {
    return _request(
      () => _dio.post<dynamic>(
        '/api/Auth/login',
        data: {'email': email, 'password': password},
      ),
      (data) => AuthSession.fromJson(_asMap(data)),
    );
  }

  Future<List<SuregiftsProduct>> getProducts({int limit = 100, int skip = 0}) {
    return _request(
      () => _dio.get<dynamic>(
        '/api/suregifts/products',
        queryParameters: {'limit': limit, 'skip': skip},
      ),
      (data) => _asList(data)
          .map((item) => SuregiftsProduct.fromJson(_asMap(item)))
          .where((product) => product.code.isNotEmpty)
          .toList(),
    );
  }

  Future<SuregiftsProduct> getProduct(String productCode) {
    return _request(
      () => _dio.get<dynamic>(
        '/api/suregifts/products/${Uri.encodeComponent(productCode)}',
      ),
      (data) => SuregiftsProduct.fromJson(_asMap(data)),
    );
  }

  Future<Cart> getCart() {
    return _request(
      () => _dio.get<dynamic>('/api/cart'),
      (data) => Cart.fromJson(_asMap(data)),
    );
  }

  Future<Cart> addCartItem({
    required String productCode,
    required double amount,
    required int quantity,
  }) {
    return _request(
      () => _dio.post<dynamic>(
        '/api/cart/items',
        data: {
          'productCode': productCode,
          'amount': amount,
          'quantity': quantity,
        },
      ),
      (data) => Cart.fromJson(_asMap(data)),
    );
  }

  Future<Cart> updateCartItem({
    required int cartItemId,
    required int quantity,
    double? amount,
  }) {
    final data = <String, dynamic>{
      'cartItemId': cartItemId,
      'quantity': quantity,
    };
    if (amount != null) {
      data['amount'] = amount;
    }

    return _request(
      () => _dio.put<dynamic>('/api/cart/items/$cartItemId', data: data),
      (data) => Cart.fromJson(_asMap(data)),
    );
  }

  Future<Cart> removeCartItem(int cartItemId) {
    return _request(
      () => _dio.delete<dynamic>('/api/cart/items/$cartItemId'),
      (data) => Cart.fromJson(_asMap(data)),
    );
  }

  Future<Cart> clearCart() {
    return _request(
      () => _dio.delete<dynamic>('/api/cart'),
      (data) => Cart.fromJson(_asMap(data)),
    );
  }

  Future<CartTotal> getCartTotal() {
    return _request(
      () => _dio.get<dynamic>('/api/cart/total'),
      (data) => CartTotal.fromJson(_asMap(data)),
    );
  }

  Future<CartTotal> calculateCheckoutTotal() {
    return _request(
      () => _dio.post<dynamic>('/api/checkout/calculate-total'),
      (data) => CartTotal.fromJson(_asMap(data)),
    );
  }

  Future<CheckoutResult> checkout() {
    return _request(
      () => _dio.post<dynamic>('/api/checkout'),
      (data) => CheckoutResult.fromJson(_asMap(data)),
    );
  }

  Future<List<Voucher>> getVouchers() {
    return _request(
      () => _dio.get<dynamic>('/api/vouchers'),
      (data) =>
          _asList(data).map((item) => Voucher.fromJson(_asMap(item))).toList(),
    );
  }

  Future<Voucher> getVoucher(int voucherId) {
    return _request(
      () => _dio.get<dynamic>('/api/vouchers/$voucherId'),
      (data) => Voucher.fromJson(_asMap(data)),
    );
  }

  Future<List<OrderRecord>> getOrders() {
    return _request(
      () => _dio.get<dynamic>('/api/orders'),
      (data) => _objectList(data, const [
        'orders',
        'items',
        'data',
      ]).map((item) => OrderRecord.fromJson(_asMap(item))).toList(),
    );
  }

  Future<OrderRecord> getOrder(int orderId) {
    return _request(
      () => _dio.get<dynamic>('/api/orders/$orderId'),
      (data) => OrderRecord.fromJson(_asMap(data)),
    );
  }

  Future<List<VoucherOperation>> getVoucherOperations(int voucherId) {
    return _request(
      () => _dio.get<dynamic>('/api/vouchers/$voucherId/operations'),
      (data) => _objectList(data, const [
        'operations',
        'items',
        'data',
      ]).map((item) => VoucherOperation.fromJson(_asMap(item))).toList(),
    );
  }

  Future<T> _request<T>(
    Future<Response<dynamic>> Function() request,
    T Function(dynamic data) parse,
  ) async {
    try {
      final response = await request();
      final statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        return parse(response.data);
      }

      if (statusCode == 401) {
        await _sessionStore.clear();
        _sessionExpiredBus.notify();
        throw const UnauthorizedException();
      }

      throw AppException(
        message: _extractErrorMessage(response.data),
        code: _extractErrorCode(response.data),
        statusCode: statusCode,
      );
    } on DioException catch (error) {
      throw AppException(message: _networkMessage(error));
    }
  }

  static Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }

  static List<dynamic> _asList(dynamic data) {
    if (data is List) return data;
    return const [];
  }

  static List<dynamic> _objectList(dynamic data, List<String> keys) {
    if (data is List) return data;
    final map = _asMap(data);
    for (final key in keys) {
      final value = map[key];
      if (value is List) return value;
    }
    return const [];
  }

  static String? _extractErrorCode(dynamic data) {
    final map = _asMap(data);
    return map['error']?.toString();
  }

  static String _extractErrorMessage(dynamic data) {
    final map = _asMap(data);
    final message = map['message']?.toString();
    if (message != null && message.trim().isNotEmpty) {
      return message;
    }
    return 'We could not complete that request. Please try again.';
  }

  static String _networkMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The request took too long. Please check your connection.';
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
        return 'The server returned an unexpected response.';
      case DioExceptionType.cancel:
        return 'The request was cancelled.';
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return 'Network connection failed. Please try again.';
    }
  }
}
