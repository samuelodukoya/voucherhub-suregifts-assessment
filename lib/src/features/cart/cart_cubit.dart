import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_exception.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';

enum CartStatus { initial, loading, loaded, error }

class CartState extends Equatable {
  const CartState({
    required this.status,
    required this.cart,
    this.total,
    this.errorMessage,
    this.isMutating = false,
  });

  CartState.initial()
    : status = CartStatus.initial,
      cart = Cart.empty(),
      total = null,
      errorMessage = null,
      isMutating = false;

  final CartStatus status;
  final Cart cart;
  final CartTotal? total;
  final String? errorMessage;
  final bool isMutating;

  CartState copyWith({
    CartStatus? status,
    Cart? cart,
    CartTotal? total,
    bool clearTotal = false,
    String? errorMessage,
    bool clearError = false,
    bool? isMutating,
  }) {
    return CartState(
      status: status ?? this.status,
      cart: cart ?? this.cart,
      total: clearTotal ? null : total ?? this.total,
      errorMessage: clearError ? null : errorMessage,
      isMutating: isMutating ?? this.isMutating,
    );
  }

  @override
  List<Object?> get props => [status, cart, total, errorMessage, isMutating];
}

class CartCubit extends Cubit<CartState> {
  CartCubit({required CartRepository cartRepository})
    : _cartRepository = cartRepository,
      super(CartState.initial());

  final CartRepository _cartRepository;

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      emit(state.copyWith(status: CartStatus.loading, clearError: true));
    }
    try {
      final cart = await _cartRepository.getCart();
      final total = cart.isEmpty ? null : await _cartRepository.getTotal();
      emit(CartState(status: CartStatus.loaded, cart: cart, total: total));
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: CartStatus.error,
          errorMessage: error.message,
          isMutating: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: CartStatus.error,
          errorMessage: 'Cart could not be loaded.',
          isMutating: false,
        ),
      );
    }
  }

  Future<void> addItem({
    required String productCode,
    required double amount,
    required int quantity,
  }) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    try {
      final cart = await _cartRepository.addItem(
        productCode: productCode,
        amount: amount,
        quantity: quantity,
      );
      final total = cart.isEmpty ? null : await _cartRepository.getTotal();
      emit(CartState(status: CartStatus.loaded, cart: cart, total: total));
    } on AppException catch (error) {
      emit(state.copyWith(errorMessage: error.message, isMutating: false));
    } catch (_) {
      emit(
        state.copyWith(
          errorMessage: 'Item could not be added to cart.',
          isMutating: false,
        ),
      );
    }
  }

  Future<void> updateQuantity(CartItem item, int quantity) async {
    if (quantity <= 0) return;
    emit(state.copyWith(isMutating: true, clearError: true));
    try {
      final cart = await _cartRepository.updateItem(
        cartItemId: item.id,
        quantity: quantity,
        amount: item.unitPrice,
      );
      final total = cart.isEmpty ? null : await _cartRepository.getTotal();
      emit(CartState(status: CartStatus.loaded, cart: cart, total: total));
    } on AppException catch (error) {
      emit(state.copyWith(errorMessage: error.message, isMutating: false));
    } catch (_) {
      emit(
        state.copyWith(
          errorMessage: 'Cart item could not be updated.',
          isMutating: false,
        ),
      );
    }
  }

  Future<void> removeItem(CartItem item) async {
    emit(state.copyWith(isMutating: true, clearError: true));
    try {
      final cart = await _cartRepository.removeItem(item.id);
      final total = cart.isEmpty ? null : await _cartRepository.getTotal();
      emit(CartState(status: CartStatus.loaded, cart: cart, total: total));
    } on AppException catch (error) {
      emit(state.copyWith(errorMessage: error.message, isMutating: false));
    } catch (_) {
      emit(
        state.copyWith(
          errorMessage: 'Cart item could not be removed.',
          isMutating: false,
        ),
      );
    }
  }

  Future<void> clearCart() async {
    if (state.cart.isEmpty) return;
    emit(state.copyWith(isMutating: true, clearError: true));
    try {
      final cart = await _cartRepository.clearCart(state.cart);
      emit(CartState(status: CartStatus.loaded, cart: cart));
    } on AppException catch (error) {
      emit(state.copyWith(errorMessage: error.message, isMutating: false));
    } catch (_) {
      emit(
        state.copyWith(
          errorMessage: 'Cart could not be cleared.',
          isMutating: false,
        ),
      );
    }
  }

  Future<void> calculateTotal() async {
    if (state.cart.isEmpty) return;
    emit(state.copyWith(isMutating: true, clearError: true));
    try {
      final total = await _cartRepository.getTotal();
      emit(
        state.copyWith(
          status: CartStatus.loaded,
          total: total,
          isMutating: false,
          clearError: true,
        ),
      );
    } on AppException catch (error) {
      emit(state.copyWith(errorMessage: error.message, isMutating: false));
    } catch (_) {
      emit(
        state.copyWith(
          errorMessage: 'Cart total could not be calculated.',
          isMutating: false,
        ),
      );
    }
  }
}
