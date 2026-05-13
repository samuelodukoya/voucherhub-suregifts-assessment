import 'package:flutter_test/flutter_test.dart';
import 'package:suregifts_assessment/src/data/models.dart';

void main() {
  test('product parser handles fixed denominations', () {
    final product = SuregiftsProduct.fromJson({
      'code': 'SHOP-001',
      'name': 'Shop Voucher',
      'currency': 'NGN',
      'denominations': [5000, 1000, 2500],
      'redemptionDetails': ['Use at checkout'],
      'validity': {'type': 'Month', 'value': 6},
    });

    expect(product.code, 'SHOP-001');
    expect(product.hasFixedDenominations, isTrue);
    expect(product.denominations, [1000, 2500, 5000]);
    expect(product.validity.label, '6 Months');
  });

  test('cart parser tolerates missing item list', () {
    final cart = Cart.fromJson({
      'cartId': 1,
      'subtotal': 0,
      'currency': 'NGN',
      'items': null,
    });

    expect(cart.isEmpty, isTrue);
    expect(cart.currency, 'NGN');
  });

  test('voucher parser handles optional redeemable values', () {
    final voucher = Voucher.fromJson({
      'id': 7,
      'orderId': 21,
      'productName': 'Airtime',
      'amount': 1000,
      'currency': 'NGN',
      'createdAtUtc': '2026-05-13T10:00:00Z',
    });

    expect(voucher.hasRedeemableCode, isFalse);
    expect(voucher.pin, isEmpty);
    expect(voucher.orderId, 21);
  });

  test('order records can be derived from voucher history', () {
    final vouchers = [
      Voucher.fromJson({
        'id': 1,
        'orderId': 44,
        'productName': 'Food Voucher',
        'amount': 2000,
        'currency': 'NGN',
        'voucherCode': 'ABC123',
        'createdAtUtc': '2026-05-13T10:00:00Z',
      }),
      Voucher.fromJson({
        'id': 2,
        'orderId': 44,
        'productName': 'Movie Voucher',
        'amount': 3000,
        'currency': 'NGN',
        'voucherCode': 'XYZ987',
        'createdAtUtc': '2026-05-13T11:00:00Z',
      }),
    ];

    final order = OrderRecord.fromVouchers(44, vouchers);

    expect(order.orderId, 44);
    expect(order.voucherCount, 2);
    expect(order.totalAmount, 5000);
    expect(order.status, OrderStatus.purchaseSuccessful);
  });

  test('voucher operations are derived when the operations api is absent', () {
    final voucher = Voucher.fromJson({
      'id': 9,
      'orderId': 77,
      'productName': 'Store Voucher',
      'amount': 1500,
      'currency': 'NGN',
      'createdAtUtc': '2026-05-13T10:00:00Z',
    });

    final operations = voucher.derivedOperations;

    expect(operations, hasLength(2));
    expect(operations.first.title, 'Purchased');
    expect(operations.last.status, 'PurchaseProcessing');
  });
}
