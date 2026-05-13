import 'package:equatable/equatable.dart';

double _doubleValue(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

int _intValue(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? _nullableDate(dynamic value) {
  final raw = value?.toString();
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}

DateTime _dateValue(dynamic value) {
  return _nullableDate(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
}

List<String> _stringList(dynamic value) {
  if (value is! List) return const [];
  return value
      .map((item) => item?.toString() ?? '')
      .where((item) => item.trim().isNotEmpty)
      .toList();
}

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: _intValue(json['id']),
      email: json['email']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
    );
  }

  final int id;
  final String email;
  final String firstName;
  final String lastName;

  String get displayName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? email : name;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'firstName': firstName,
    'lastName': lastName,
  };

  @override
  List<Object?> get props => [id, email, firstName, lastName];
}

class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    required this.expiresAtUtc,
    required this.user,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['accessToken']?.toString() ?? '',
      expiresAtUtc:
          DateTime.tryParse(json['expiresAtUtc']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      user: AppUser.fromJson(
        Map<String, dynamic>.from(json['user'] as Map? ?? const {}),
      ),
    );
  }

  final String accessToken;
  final DateTime expiresAtUtc;
  final AppUser user;

  bool get isExpired => DateTime.now().toUtc().isAfter(expiresAtUtc);

  @override
  List<Object?> get props => [accessToken, expiresAtUtc, user];
}

class SuregiftsValidity extends Equatable {
  const SuregiftsValidity({required this.type, required this.value});

  factory SuregiftsValidity.fromJson(Map<String, dynamic> json) {
    return SuregiftsValidity(
      type: json['type']?.toString() ?? '',
      value: _intValue(json['value']),
    );
  }

  final String type;
  final int value;

  String get label {
    if (type.isEmpty || value == 0) return '';
    return '$value $type${value == 1 ? '' : 's'}';
  }

  @override
  List<Object?> get props => [type, value];
}

class SuregiftsProduct extends Equatable {
  const SuregiftsProduct({
    required this.code,
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.currency,
    required this.minValue,
    required this.maxValue,
    required this.denominations,
    required this.redemptionDetails,
    required this.countries,
    required this.stores,
    required this.categories,
    required this.validity,
  });

  factory SuregiftsProduct.fromJson(Map<String, dynamic> json) {
    final denominations = json['denominations'] is List
        ? (json['denominations'] as List).map(_doubleValue).toList()
        : <double>[];
    denominations.sort();

    return SuregiftsProduct(
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unnamed voucher',
      imageUrl: json['imageUrl']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      currency: json['currency']?.toString() ?? 'NGN',
      minValue: _doubleValue(json['minValue']),
      maxValue: _doubleValue(json['maxValue']),
      denominations: denominations,
      redemptionDetails: _stringList(json['redemptionDetails']),
      countries: _stringList(json['countries']),
      stores: _stringList(json['stores']),
      categories: _stringList(json['categories']),
      validity: SuregiftsValidity.fromJson(
        Map<String, dynamic>.from(json['validity'] as Map? ?? const {}),
      ),
    );
  }

  final String code;
  final String name;
  final String imageUrl;
  final String description;
  final String currency;
  final double minValue;
  final double maxValue;
  final List<double> denominations;
  final List<String> redemptionDetails;
  final List<String> countries;
  final List<String> stores;
  final List<String> categories;
  final SuregiftsValidity validity;

  bool get hasFixedDenominations => denominations.isNotEmpty;

  double? get firstAllowedAmount {
    if (denominations.isNotEmpty) return denominations.first;
    if (minValue > 0) return minValue;
    return null;
  }

  @override
  List<Object?> get props => [
    code,
    name,
    imageUrl,
    description,
    currency,
    minValue,
    maxValue,
    denominations,
    redemptionDetails,
    countries,
    stores,
    categories,
    validity,
  ];
}

class CartItem extends Equatable {
  const CartItem({
    required this.id,
    required this.productCode,
    required this.productName,
    required this.productImageUrl,
    required this.unitPrice,
    required this.currency,
    required this.quantity,
    required this.subtotal,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: _intValue(json['id']),
      productCode: json['productCode']?.toString() ?? '',
      productName: json['productName']?.toString() ?? 'Voucher',
      productImageUrl: json['productImageUrl']?.toString() ?? '',
      unitPrice: _doubleValue(json['unitPrice']),
      currency: json['currency']?.toString() ?? 'NGN',
      quantity: _intValue(json['quantity']),
      subtotal: _doubleValue(json['subtotal']),
    );
  }

  final int id;
  final String productCode;
  final String productName;
  final String productImageUrl;
  final double unitPrice;
  final String currency;
  final int quantity;
  final double subtotal;

  @override
  List<Object?> get props => [
    id,
    productCode,
    productName,
    productImageUrl,
    unitPrice,
    currency,
    quantity,
    subtotal,
  ];
}

class Cart extends Equatable {
  const Cart({
    required this.cartId,
    required this.items,
    required this.subtotal,
    required this.currency,
  });

  factory Cart.empty() {
    return const Cart(cartId: 0, items: [], subtotal: 0, currency: 'NGN');
  }

  factory Cart.fromJson(Map<String, dynamic> json) {
    return Cart(
      cartId: _intValue(json['cartId']),
      items: json['items'] is List
          ? (json['items'] as List)
                .map(
                  (item) => CartItem.fromJson(
                    Map<String, dynamic>.from(item as Map? ?? const {}),
                  ),
                )
                .toList()
          : const [],
      subtotal: _doubleValue(json['subtotal']),
      currency: json['currency']?.toString() ?? 'NGN',
    );
  }

  final int cartId;
  final List<CartItem> items;
  final double subtotal;
  final String currency;

  bool get isEmpty => items.isEmpty;
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  @override
  List<Object?> get props => [cartId, items, subtotal, currency];
}

class CartTotal extends Equatable {
  const CartTotal({
    required this.subtotal,
    required this.fees,
    required this.total,
    required this.currency,
  });

  factory CartTotal.fromJson(Map<String, dynamic> json) {
    return CartTotal(
      subtotal: _doubleValue(json['subtotal']),
      fees: _doubleValue(json['fees']),
      total: _doubleValue(json['total']),
      currency: json['currency']?.toString() ?? 'NGN',
    );
  }

  final double subtotal;
  final double fees;
  final double total;
  final String currency;

  @override
  List<Object?> get props => [subtotal, fees, total, currency];
}

enum OrderStatus {
  pending,
  paymentSuccessful,
  purchaseProcessing,
  purchaseSuccessful,
  purchaseFailed,
}

OrderStatus orderStatusFromJson(dynamic value) {
  switch (value?.toString()) {
    case 'PaymentSuccessful':
      return OrderStatus.paymentSuccessful;
    case 'PurchaseProcessing':
      return OrderStatus.purchaseProcessing;
    case 'PurchaseSuccessful':
      return OrderStatus.purchaseSuccessful;
    case 'PurchaseFailed':
      return OrderStatus.purchaseFailed;
    case 'Pending':
    default:
      return OrderStatus.pending;
  }
}

String orderStatusLabel(OrderStatus status) {
  switch (status) {
    case OrderStatus.pending:
      return 'Pending';
    case OrderStatus.paymentSuccessful:
      return 'Payment successful';
    case OrderStatus.purchaseProcessing:
      return 'Purchase processing';
    case OrderStatus.purchaseSuccessful:
      return 'Purchase successful';
    case OrderStatus.purchaseFailed:
      return 'Purchase failed';
  }
}

class CheckoutResult extends Equatable {
  const CheckoutResult({
    required this.orderId,
    required this.paymentReference,
    required this.status,
    required this.totalAmount,
    required this.currency,
    required this.suregiftsOrderId,
    required this.failureReason,
    required this.vouchers,
  });

  factory CheckoutResult.fromJson(Map<String, dynamic> json) {
    return CheckoutResult(
      orderId: _intValue(json['orderId']),
      paymentReference: json['paymentReference']?.toString() ?? '',
      status: orderStatusFromJson(json['status']),
      totalAmount: _doubleValue(json['totalAmount']),
      currency: json['currency']?.toString() ?? 'NGN',
      suregiftsOrderId: json['suregiftsOrderId']?.toString() ?? '',
      failureReason: json['failureReason']?.toString() ?? '',
      vouchers: json['vouchers'] is List
          ? (json['vouchers'] as List)
                .map(
                  (item) => Voucher.fromJson(
                    Map<String, dynamic>.from(item as Map? ?? const {}),
                  ),
                )
                .toList()
          : const [],
    );
  }

  final int orderId;
  final String paymentReference;
  final OrderStatus status;
  final double totalAmount;
  final String currency;
  final String suregiftsOrderId;
  final String failureReason;
  final List<Voucher> vouchers;

  bool get isFailure => status == OrderStatus.purchaseFailed;

  @override
  List<Object?> get props => [
    orderId,
    paymentReference,
    status,
    totalAmount,
    currency,
    suregiftsOrderId,
    failureReason,
    vouchers,
  ];
}

class Voucher extends Equatable {
  const Voucher({
    required this.id,
    required this.orderId,
    required this.productCode,
    required this.productName,
    required this.productImageUrl,
    required this.amount,
    required this.currency,
    required this.voucherCode,
    required this.pin,
    required this.serialNumber,
    required this.expiryDate,
    required this.suregiftsVoucherId,
    required this.suregiftsOrderId,
    required this.createdAtUtc,
  });

  factory Voucher.fromJson(Map<String, dynamic> json) {
    return Voucher(
      id: _intValue(json['id']),
      orderId: _intValue(json['orderId']),
      productCode: json['productCode']?.toString() ?? '',
      productName: json['productName']?.toString() ?? 'Voucher',
      productImageUrl: json['productImageUrl']?.toString() ?? '',
      amount: _doubleValue(json['amount']),
      currency: json['currency']?.toString() ?? 'NGN',
      voucherCode: json['voucherCode']?.toString() ?? '',
      pin: json['pin']?.toString() ?? '',
      serialNumber: json['serialNumber']?.toString() ?? '',
      expiryDate: _nullableDate(json['expiryDate']),
      suregiftsVoucherId: json['suregiftsVoucherId']?.toString() ?? '',
      suregiftsOrderId: json['suregiftsOrderId']?.toString() ?? '',
      createdAtUtc: _dateValue(json['createdAtUtc']),
    );
  }

  final int id;
  final int orderId;
  final String productCode;
  final String productName;
  final String productImageUrl;
  final double amount;
  final String currency;
  final String voucherCode;
  final String pin;
  final String serialNumber;
  final DateTime? expiryDate;
  final String suregiftsVoucherId;
  final String suregiftsOrderId;
  final DateTime createdAtUtc;

  bool get hasRedeemableCode => voucherCode.isNotEmpty;

  List<VoucherOperation> get derivedOperations {
    return [
      VoucherOperation(
        title: 'Purchased',
        status: 'Purchased',
        occurredAt: createdAtUtc,
        details: 'Voucher was created for order $orderId.',
      ),
      VoucherOperation(
        title: hasRedeemableCode ? 'Delivered' : 'Processing',
        status: hasRedeemableCode ? 'Delivered' : 'PurchaseProcessing',
        occurredAt: hasRedeemableCode ? createdAtUtc : null,
        details: hasRedeemableCode
            ? 'Redeemable values are available.'
            : 'Voucher values are not available yet.',
      ),
    ];
  }

  @override
  List<Object?> get props => [
    id,
    orderId,
    productCode,
    productName,
    productImageUrl,
    amount,
    currency,
    voucherCode,
    pin,
    serialNumber,
    expiryDate,
    suregiftsVoucherId,
    suregiftsOrderId,
    createdAtUtc,
  ];
}

class VoucherOperation extends Equatable {
  const VoucherOperation({
    required this.title,
    required this.status,
    required this.occurredAt,
    required this.details,
  });

  factory VoucherOperation.fromJson(Map<String, dynamic> json) {
    final status = json['status']?.toString() ?? '';
    final title =
        json['title']?.toString() ??
        json['operation']?.toString() ??
        json['type']?.toString() ??
        status;
    return VoucherOperation(
      title: title.isEmpty ? 'Operation' : title,
      status: status.isEmpty ? title : status,
      occurredAt: _nullableDate(
        json['occurredAtUtc'] ?? json['createdAtUtc'] ?? json['date'],
      ),
      details:
          json['message']?.toString() ??
          json['description']?.toString() ??
          json['details']?.toString() ??
          '',
    );
  }

  final String title;
  final String status;
  final DateTime? occurredAt;
  final String details;

  bool get isFailure {
    final value = '$title $status'.toLowerCase();
    return value.contains('failed') || value.contains('failure');
  }

  @override
  List<Object?> get props => [title, status, occurredAt, details];
}

class OrderRecord extends Equatable {
  const OrderRecord({
    required this.orderId,
    required this.createdAtUtc,
    required this.status,
    required this.totalAmount,
    required this.currency,
    required this.voucherCount,
    required this.vouchers,
  });

  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    final vouchers = _parseVouchers(json['vouchers']);
    final orderId = _intValue(json['orderId'] ?? json['id']);
    final explicitTotal = _doubleValue(
      json['totalAmount'] ?? json['total'] ?? json['amount'],
    );
    final explicitCount = _intValue(
      json['voucherCount'] ?? json['numberOfVouchers'] ?? json['vouchersCount'],
    );
    final explicitDate = _nullableDate(
      json['createdAtUtc'] ?? json['createdAt'] ?? json['orderDate'],
    );
    return OrderRecord(
      orderId: orderId,
      createdAtUtc: explicitDate ?? _latestVoucherDate(vouchers),
      status: json['status'] == null
          ? _statusFromVouchers(vouchers)
          : orderStatusFromJson(json['status']),
      totalAmount: explicitTotal > 0 ? explicitTotal : _voucherTotal(vouchers),
      currency:
          json['currency']?.toString() ??
          (vouchers.isEmpty ? 'NGN' : vouchers.first.currency),
      voucherCount: explicitCount > 0 ? explicitCount : vouchers.length,
      vouchers: vouchers,
    );
  }

  factory OrderRecord.fromVouchers(int orderId, List<Voucher> vouchers) {
    return OrderRecord(
      orderId: orderId,
      createdAtUtc: _latestVoucherDate(vouchers),
      status: _statusFromVouchers(vouchers),
      totalAmount: _voucherTotal(vouchers),
      currency: vouchers.isEmpty ? 'NGN' : vouchers.first.currency,
      voucherCount: vouchers.length,
      vouchers: vouchers,
    );
  }

  final int orderId;
  final DateTime createdAtUtc;
  final OrderStatus status;
  final double totalAmount;
  final String currency;
  final int voucherCount;
  final List<Voucher> vouchers;

  @override
  List<Object?> get props => [
    orderId,
    createdAtUtc,
    status,
    totalAmount,
    currency,
    voucherCount,
    vouchers,
  ];
}

List<Voucher> _parseVouchers(dynamic value) {
  if (value is! List) return const [];
  return value
      .map(
        (item) => Voucher.fromJson(
          Map<String, dynamic>.from(item as Map? ?? const {}),
        ),
      )
      .toList();
}

DateTime _latestVoucherDate(List<Voucher> vouchers) {
  if (vouchers.isEmpty) return DateTime.fromMillisecondsSinceEpoch(0);
  return vouchers
      .map((voucher) => voucher.createdAtUtc)
      .reduce((a, b) => a.isAfter(b) ? a : b);
}

double _voucherTotal(List<Voucher> vouchers) {
  return vouchers.fold(0, (sum, voucher) => sum + voucher.amount);
}

OrderStatus _statusFromVouchers(List<Voucher> vouchers) {
  if (vouchers.isEmpty) return OrderStatus.pending;
  if (vouchers.every((voucher) => voucher.hasRedeemableCode)) {
    return OrderStatus.purchaseSuccessful;
  }
  return OrderStatus.purchaseProcessing;
}
