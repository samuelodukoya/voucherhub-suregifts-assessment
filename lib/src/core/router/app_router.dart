import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_bloc.dart';
import '../../features/auth/login_page.dart';
import '../../features/cart/cart_page.dart';
import '../../features/catalog/catalog_page.dart';
import '../../features/catalog/product_detail_page.dart';
import '../../features/checkout/checkout_result_page.dart';
import '../../features/onboarding/onboarding_cubit.dart';
import '../../features/onboarding/onboarding_page.dart';
import '../../features/orders/orders_page.dart';
import '../../features/shell/main_shell.dart';
import '../../features/vouchers/voucher_detail_page.dart';
import '../../features/vouchers/vouchers_page.dart';
import '../widgets/brand_logo.dart';

GoRouter createAppRouter(AuthBloc authBloc, OnboardingCubit onboardingCubit) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream([
      authBloc.stream,
      onboardingCubit.stream,
    ]),
    redirect: (context, state) {
      final status = authBloc.state.status;
      final onboardingStatus = onboardingCubit.state.status;
      final location = state.matchedLocation;

      if (onboardingStatus == OnboardingStatus.unknown) {
        return location == '/splash' ? null : '/splash';
      }

      if (onboardingStatus == OnboardingStatus.notSeen) {
        return location == '/onboarding' ? null : '/onboarding';
      }

      if (location == '/onboarding') {
        if (status == AuthStatus.authenticated) return '/catalog';
        return status == AuthStatus.unknown ? '/splash' : '/login';
      }

      if (status == AuthStatus.unknown) {
        return location == '/splash' ? null : '/splash';
      }

      final isLogin = location == '/login';
      final isSplash = location == '/splash';
      final isRoot = location == '/';

      if (status == AuthStatus.authenticated &&
          (isLogin || isSplash || isRoot)) {
        return '/catalog';
      }

      if (status != AuthStatus.authenticated && !isLogin) {
        return '/login';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/', redirect: (context, state) => '/catalog'),
          GoRoute(
            path: '/catalog',
            builder: (context, state) => const CatalogPage(),
          ),
          GoRoute(
            path: '/products/:code',
            builder: (context, state) => ProductDetailPage(
              productCode: Uri.decodeComponent(
                state.pathParameters['code'] ?? '',
              ),
            ),
          ),
          GoRoute(path: '/cart', builder: (context, state) => const CartPage()),
          GoRoute(
            path: '/checkout-result',
            builder: (context, state) => const CheckoutResultPage(),
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrdersPage(),
          ),
          GoRoute(
            path: '/orders/:id',
            builder: (context, state) => OrderDetailPage(
              orderId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
            ),
          ),
          GoRoute(
            path: '/vouchers',
            builder: (context, state) => const VouchersPage(),
          ),
          GoRoute(
            path: '/vouchers/:id',
            builder: (context, state) => VoucherDetailPage(
              voucherId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
            ),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(List<Stream<dynamic>> streams) {
    notifyListeners();
    _subscriptions = streams
        .map(
          (stream) =>
              stream.asBroadcastStream().listen((_) => notifyListeners()),
        )
        .toList();
  }

  late final List<StreamSubscription<dynamic>> _subscriptions;

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 74,
              alignment: Alignment.center,
              child: const BrandLogo(size: 72, framed: true),
            ),
            const SizedBox(height: 18),
            Text(
              'SureGifts',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
