import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_exception.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';

enum CheckoutStatus { initial, loading, success, failure }

class CheckoutState extends Equatable {
  const CheckoutState({required this.status, this.result, this.errorMessage});

  const CheckoutState.initial()
    : status = CheckoutStatus.initial,
      result = null,
      errorMessage = null;

  final CheckoutStatus status;
  final CheckoutResult? result;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, result, errorMessage];
}

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit({required CheckoutRepository checkoutRepository})
    : _checkoutRepository = checkoutRepository,
      super(const CheckoutState.initial());

  final CheckoutRepository _checkoutRepository;

  Future<void> checkout() async {
    emit(const CheckoutState(status: CheckoutStatus.loading));
    try {
      final result = await _checkoutRepository.checkout();
      emit(CheckoutState(status: CheckoutStatus.success, result: result));
    } on AppException catch (error) {
      emit(
        CheckoutState(
          status: CheckoutStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        const CheckoutState(
          status: CheckoutStatus.failure,
          errorMessage: 'Checkout could not be completed.',
        ),
      );
    }
  }
}
