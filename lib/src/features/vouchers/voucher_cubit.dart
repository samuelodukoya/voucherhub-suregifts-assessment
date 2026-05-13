import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_exception.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../catalog/catalog_cubit.dart';

class VoucherListState extends Equatable {
  const VoucherListState({
    required this.status,
    required this.vouchers,
    this.errorMessage,
  });

  const VoucherListState.initial()
    : status = LoadStatus.initial,
      vouchers = const [],
      errorMessage = null;

  final LoadStatus status;
  final List<Voucher> vouchers;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, vouchers, errorMessage];
}

class VoucherListCubit extends Cubit<VoucherListState> {
  VoucherListCubit({required VoucherRepository voucherRepository})
    : _voucherRepository = voucherRepository,
      super(const VoucherListState.initial());

  final VoucherRepository _voucherRepository;

  Future<void> load({bool force = false}) async {
    if (!force && state.status == LoadStatus.loaded) return;
    emit(
      VoucherListState(status: LoadStatus.loading, vouchers: state.vouchers),
    );
    try {
      final vouchers = await _voucherRepository.getVouchers();
      emit(VoucherListState(status: LoadStatus.loaded, vouchers: vouchers));
    } on AppException catch (error) {
      emit(
        VoucherListState(
          status: LoadStatus.error,
          vouchers: state.vouchers,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        VoucherListState(
          status: LoadStatus.error,
          vouchers: state.vouchers,
          errorMessage: 'Vouchers could not be loaded.',
        ),
      );
    }
  }
}

class VoucherDetailState extends Equatable {
  const VoucherDetailState({
    required this.status,
    this.voucher,
    this.product,
    this.operations = const [],
    this.errorMessage,
  });

  const VoucherDetailState.initial()
    : status = LoadStatus.initial,
      voucher = null,
      product = null,
      operations = const [],
      errorMessage = null;

  final LoadStatus status;
  final Voucher? voucher;
  final SuregiftsProduct? product;
  final List<VoucherOperation> operations;
  final String? errorMessage;

  @override
  List<Object?> get props => [
    status,
    voucher,
    product,
    operations,
    errorMessage,
  ];
}

class VoucherDetailCubit extends Cubit<VoucherDetailState> {
  VoucherDetailCubit({
    required VoucherRepository voucherRepository,
    required ProductRepository productRepository,
    required OrderRepository orderRepository,
  }) : _voucherRepository = voucherRepository,
       _productRepository = productRepository,
       _orderRepository = orderRepository,
       super(const VoucherDetailState.initial());

  final VoucherRepository _voucherRepository;
  final ProductRepository _productRepository;
  final OrderRepository _orderRepository;

  Future<void> load(int voucherId) async {
    emit(const VoucherDetailState(status: LoadStatus.loading));
    try {
      final voucher = await _voucherRepository.getVoucher(voucherId);
      SuregiftsProduct? product;
      if (voucher.productCode.isNotEmpty) {
        try {
          product = await _productRepository.getProduct(voucher.productCode);
        } catch (_) {
          product = null;
        }
      }
      final operations = await _orderRepository.getVoucherOperations(voucher);
      emit(
        VoucherDetailState(
          status: LoadStatus.loaded,
          voucher: voucher,
          product: product,
          operations: operations,
        ),
      );
    } on AppException catch (error) {
      emit(
        VoucherDetailState(
          status: LoadStatus.error,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        const VoucherDetailState(
          status: LoadStatus.error,
          errorMessage: 'Voucher details could not be loaded.',
        ),
      );
    }
  }
}
