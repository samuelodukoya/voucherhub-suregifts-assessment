import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_exception.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../catalog/catalog_cubit.dart';

class OrderListState extends Equatable {
  const OrderListState({
    required this.status,
    required this.orders,
    this.errorMessage,
  });

  const OrderListState.initial()
    : status = LoadStatus.initial,
      orders = const [],
      errorMessage = null;

  final LoadStatus status;
  final List<OrderRecord> orders;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, orders, errorMessage];
}

class OrderListCubit extends Cubit<OrderListState> {
  OrderListCubit({required OrderRepository orderRepository})
    : _orderRepository = orderRepository,
      super(const OrderListState.initial());

  final OrderRepository _orderRepository;

  Future<void> load({bool force = false}) async {
    if (!force && state.status == LoadStatus.loaded) return;
    emit(OrderListState(status: LoadStatus.loading, orders: state.orders));
    try {
      final orders = await _orderRepository.getOrders();
      emit(OrderListState(status: LoadStatus.loaded, orders: orders));
    } on AppException catch (error) {
      emit(
        OrderListState(
          status: LoadStatus.error,
          orders: state.orders,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        OrderListState(
          status: LoadStatus.error,
          orders: state.orders,
          errorMessage: 'Orders could not be loaded.',
        ),
      );
    }
  }
}

class OrderDetailState extends Equatable {
  const OrderDetailState({required this.status, this.order, this.errorMessage});

  const OrderDetailState.initial()
    : status = LoadStatus.initial,
      order = null,
      errorMessage = null;

  final LoadStatus status;
  final OrderRecord? order;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, order, errorMessage];
}

class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit({required OrderRepository orderRepository})
    : _orderRepository = orderRepository,
      super(const OrderDetailState.initial());

  final OrderRepository _orderRepository;

  Future<void> load(int orderId) async {
    emit(const OrderDetailState(status: LoadStatus.loading));
    try {
      final order = await _orderRepository.getOrder(orderId);
      emit(OrderDetailState(status: LoadStatus.loaded, order: order));
    } on AppException catch (error) {
      emit(
        OrderDetailState(status: LoadStatus.error, errorMessage: error.message),
      );
    } catch (_) {
      emit(
        const OrderDetailState(
          status: LoadStatus.error,
          errorMessage: 'Order details could not be loaded.',
        ),
      );
    }
  }
}
