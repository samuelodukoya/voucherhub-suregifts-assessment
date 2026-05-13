import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_exception.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';

enum LoadStatus { initial, loading, loaded, error }

class ProductsState extends Equatable {
  const ProductsState({
    required this.status,
    required this.products,
    this.errorMessage,
  });

  const ProductsState.initial()
    : status = LoadStatus.initial,
      products = const [],
      errorMessage = null;

  final LoadStatus status;
  final List<SuregiftsProduct> products;
  final String? errorMessage;

  ProductsState copyWith({
    LoadStatus? status,
    List<SuregiftsProduct>? products,
    String? errorMessage,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, products, errorMessage];
}

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({required ProductRepository productRepository})
    : _productRepository = productRepository,
      super(const ProductsState.initial());

  final ProductRepository _productRepository;

  Future<void> load({bool force = false}) async {
    if (!force && state.status == LoadStatus.loaded) return;
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final products = await _productRepository.getProducts();
      emit(ProductsState(status: LoadStatus.loaded, products: products));
    } on AppException catch (error) {
      emit(
        state.copyWith(status: LoadStatus.error, errorMessage: error.message),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: LoadStatus.error,
          errorMessage: 'Products could not be loaded.',
        ),
      );
    }
  }
}

class ProductDetailState extends Equatable {
  const ProductDetailState({
    required this.status,
    this.product,
    this.errorMessage,
  });

  const ProductDetailState.initial()
    : status = LoadStatus.initial,
      product = null,
      errorMessage = null;

  final LoadStatus status;
  final SuregiftsProduct? product;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, product, errorMessage];
}

class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit({required ProductRepository productRepository})
    : _productRepository = productRepository,
      super(const ProductDetailState.initial());

  final ProductRepository _productRepository;

  Future<void> load(String code) async {
    emit(const ProductDetailState(status: LoadStatus.loading));
    try {
      final product = await _productRepository.getProduct(code);
      emit(ProductDetailState(status: LoadStatus.loaded, product: product));
    } on AppException catch (error) {
      emit(
        ProductDetailState(
          status: LoadStatus.error,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        const ProductDetailState(
          status: LoadStatus.error,
          errorMessage: 'Product details could not be loaded.',
        ),
      );
    }
  }
}
