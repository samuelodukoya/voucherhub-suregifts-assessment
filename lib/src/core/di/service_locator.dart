import 'package:get_it/get_it.dart';

import '../../data/repositories.dart';
import '../../features/auth/auth_bloc.dart';
import '../../features/cart/cart_cubit.dart';
import '../../features/catalog/catalog_cubit.dart';
import '../../features/checkout/checkout_cubit.dart';
import '../../features/onboarding/onboarding_cubit.dart';
import '../../features/orders/order_cubit.dart';
import '../../features/vouchers/voucher_cubit.dart';
import '../api/session_expired_bus.dart';
import '../api/voucherhub_api.dart';
import '../storage/session_store.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl
    ..registerLazySingleton(SessionExpiredBus.new)
    ..registerLazySingleton(SessionStore.new)
    ..registerLazySingleton(
      () => VoucherHubApi(sessionStore: sl(), sessionExpiredBus: sl()),
    )
    ..registerLazySingleton(() => AuthRepository(api: sl(), sessionStore: sl()))
    ..registerLazySingleton(() => ProductRepository(api: sl()))
    ..registerLazySingleton(() => CartRepository(api: sl()))
    ..registerLazySingleton(() => CheckoutRepository(api: sl()))
    ..registerLazySingleton(() => VoucherRepository(api: sl()))
    ..registerLazySingleton(() => OrderRepository(api: sl()))
    ..registerFactory(
      () => AuthBloc(authRepository: sl(), sessionExpiredBus: sl()),
    )
    ..registerFactory(() => OnboardingCubit(sessionStore: sl()))
    ..registerFactory(() => ProductsCubit(productRepository: sl()))
    ..registerFactory(() => ProductDetailCubit(productRepository: sl()))
    ..registerFactory(() => CartCubit(cartRepository: sl()))
    ..registerFactory(() => CheckoutCubit(checkoutRepository: sl()))
    ..registerFactory(() => VoucherListCubit(voucherRepository: sl()))
    ..registerFactory(() => OrderListCubit(orderRepository: sl()))
    ..registerFactory(() => OrderDetailCubit(orderRepository: sl()))
    ..registerFactory(
      () => VoucherDetailCubit(
        voucherRepository: sl(),
        productRepository: sl(),
        orderRepository: sl(),
      ),
    );
}
