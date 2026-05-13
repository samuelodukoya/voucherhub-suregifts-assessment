import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/state_widgets.dart';
import '../../data/models.dart';
import '../checkout/checkout_cubit.dart';
import '../orders/order_cubit.dart';
import '../vouchers/voucher_cubit.dart';
import 'cart_cubit.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  void initState() {
    super.initState();
    context.read<CartCubit>().load();
  }

  Future<void> _confirmClearCart() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('This removes every item from your current cart.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear cart'),
          ),
        ],
      ),
    );
    if (shouldClear != true || !mounted) return;
    HapticFeedback.mediumImpact();
    context.read<CartCubit>().clearCart();
  }

  void _checkout() {
    HapticFeedback.mediumImpact();
    context.read<CheckoutCubit>().checkout();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CartCubit, CartState>(
          listenWhen: (previous, current) =>
              previous.errorMessage != current.errorMessage &&
              current.errorMessage != null,
          listener: (context, state) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          },
        ),
        BlocListener<CheckoutCubit, CheckoutState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == CheckoutStatus.success,
          listener: (context, state) {
            context.read<CartCubit>().load(silent: true);
            context.read<VoucherListCubit>().load(force: true);
            context.read<OrderListCubit>().load(force: true);
            context.go('/checkout-result');
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Cart'),
          actions: [
            BlocBuilder<CartCubit, CartState>(
              builder: (context, state) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Clear cart',
                      onPressed: state.isMutating || state.cart.isEmpty
                          ? null
                          : _confirmClearCart,
                      icon: const Icon(Icons.delete_sweep_outlined),
                    ),
                    IconButton(
                      tooltip: 'Refresh cart',
                      onPressed: state.isMutating
                          ? null
                          : () => context.read<CartCubit>().load(),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state.status == CartStatus.loading && state.cart.isEmpty) {
              return const AppLoading(label: 'Loading cart');
            }
            if (state.status == CartStatus.error && state.cart.isEmpty) {
              return AppErrorState(
                message: state.errorMessage ?? 'Cart could not be loaded.',
                onRetry: () => context.read<CartCubit>().load(),
              );
            }
            if (state.cart.isEmpty) {
              return EmptyState(
                icon: Icons.shopping_cart_outlined,
                title: 'Cart is empty',
                message: 'Add a gift card from the catalogue to continue.',
                action: FilledButton.icon(
                  onPressed: () => context.go('/catalog'),
                  icon: const Icon(Icons.storefront),
                  label: const Text('Browse gift cards'),
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: ResponsiveBody(
                    padding: EdgeInsets.zero,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        ...state.cart.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _CartItemTile(item: item),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _TotalCard(state: state),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                _CheckoutFooter(cartState: state, onCheckout: _checkout),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CheckoutFooter extends StatelessWidget {
  const _CheckoutFooter({required this.cartState, required this.onCheckout});

  final CartState cartState;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutCubit, CheckoutState>(
      builder: (context, checkoutState) {
        final busy =
            cartState.isMutating ||
            checkoutState.status == CheckoutStatus.loading;
        final total = cartState.total;
        final payable = money(
          total?.total ?? cartState.cart.subtotal,
          total?.currency ?? cartState.cart.currency,
        );

        return ActionFooter(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Payable',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  Text(
                    payable,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: busy ? null : onCheckout,
                icon: checkoutState.status == CheckoutStatus.loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.lock_outline),
                label: Text(
                  checkoutState.status == CheckoutStatus.loading
                      ? 'Checking out'
                      : 'Checkout',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductImage(imageUrl: item.productImageUrl, size: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.productName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(money(item.unitPrice, item.currency)),
                  const SizedBox(height: 2),
                  Text(
                    'Subtotal ${money(item.subtotal, item.currency)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'Decrease quantity',
                        onPressed: item.quantity <= 1
                            ? null
                            : () {
                                HapticFeedback.selectionClick();
                                context.read<CartCubit>().updateQuantity(
                                  item,
                                  item.quantity - 1,
                                );
                              },
                        icon: const Icon(Icons.remove),
                      ),
                      SizedBox(
                        width: 52,
                        child: Center(
                          child: Text(
                            item.quantity.toString(),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Increase quantity',
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          context.read<CartCubit>().updateQuantity(
                            item,
                            item.quantity + 1,
                          );
                        },
                        icon: const Icon(Icons.add),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Remove item',
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          context.read<CartCubit>().removeItem(item);
                        },
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final total = state.total;
    return SectionCard(
      title: 'Order total',
      trailing: TextButton.icon(
        onPressed: state.isMutating
            ? null
            : () => context.read<CartCubit>().calculateTotal(),
        icon: const Icon(Icons.calculate_outlined),
        label: const Text('Recalculate'),
      ),
      child: Column(
        children: [
          InfoRow(label: 'Items', value: state.cart.itemCount.toString()),
          InfoRow(
            label: 'Subtotal',
            value: money(
              total?.subtotal ?? state.cart.subtotal,
              state.cart.currency,
            ),
          ),
          InfoRow(
            label: 'Fees',
            value: money(
              total?.fees ?? 0,
              total?.currency ?? state.cart.currency,
            ),
          ),
          const Divider(height: 24),
          InfoRow(
            label: 'Payable',
            value: money(
              total?.total ?? state.cart.subtotal,
              total?.currency ?? state.cart.currency,
            ),
          ),
        ],
      ),
    );
  }
}
