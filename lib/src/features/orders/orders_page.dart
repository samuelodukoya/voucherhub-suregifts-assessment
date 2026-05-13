import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/service_locator.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/state_widgets.dart';
import '../../data/models.dart';
import '../catalog/catalog_cubit.dart';
import 'order_cubit.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrderListCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          IconButton(
            tooltip: 'Refresh orders',
            onPressed: () => context.read<OrderListCubit>().load(force: true),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<OrderListCubit, OrderListState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading && state.orders.isEmpty) {
            return const AppLoading(label: 'Loading orders');
          }
          if (state.status == LoadStatus.error && state.orders.isEmpty) {
            return AppErrorState(
              message: state.errorMessage ?? 'Orders could not be loaded.',
              onRetry: () => context.read<OrderListCubit>().load(force: true),
            );
          }
          if (state.orders.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'Completed checkouts will appear here.',
              action: FilledButton.icon(
                onPressed: () => context.go('/catalog'),
                icon: const Icon(Icons.storefront),
                label: const Text('Browse gift cards'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<OrderListCubit>().load(force: true),
            child: ResponsiveBody(
              padding: EdgeInsets.zero,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.orders.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _OrderTile(order: state.orders[index]),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OrderDetailCubit>()..load(orderId),
      child: _OrderDetailView(orderId: orderId),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView({required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading) {
            return const AppLoading(label: 'Loading order');
          }
          if (state.status == LoadStatus.error || state.order == null) {
            return AppErrorState(
              message: state.errorMessage ?? 'Order could not be loaded.',
              onRetry: () => context.read<OrderDetailCubit>().load(orderId),
            );
          }

          final order = state.order!;
          return ResponsiveBody(
            padding: EdgeInsets.zero,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusPill(
                          icon: order.status == OrderStatus.purchaseFailed
                              ? Icons.error_outline
                              : Icons.receipt_long_outlined,
                          label: orderStatusLabel(order.status),
                          color: order.status == OrderStatus.purchaseFailed
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Order #${order.orderId}',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Text(dateLabel(order.createdAtUtc)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Summary',
                  child: Column(
                    children: [
                      InfoRow(
                        label: 'Total',
                        value: money(order.totalAmount, order.currency),
                      ),
                      InfoRow(
                        label: 'Vouchers',
                        value: order.voucherCount.toString(),
                      ),
                      InfoRow(
                        label: 'Status',
                        value: orderStatusLabel(order.status),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Purchased vouchers',
                  child: order.vouchers.isEmpty
                      ? const Text('No voucher records were returned yet.')
                      : Column(
                          children: order.vouchers
                              .map(
                                (voucher) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _OrderVoucherTile(voucher: voucher),
                                ),
                              )
                              .toList(),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final OrderRecord order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          HapticFeedback.selectionClick();
          context.push('/orders/${order.orderId}');
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(
                  context,
                ).colorScheme.onPrimaryContainer,
                child: const Icon(Icons.receipt_long_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.orderId}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(dateLabel(order.createdAtUtc)),
                    const SizedBox(height: 4),
                    Text(
                      '${money(order.totalAmount, order.currency)} - ${order.voucherCount} voucher${order.voucherCount == 1 ? '' : 's'}',
                    ),
                    const SizedBox(height: 6),
                    StatusPill(
                      icon: order.status == OrderStatus.purchaseFailed
                          ? Icons.error_outline
                          : Icons.verified_outlined,
                      label: orderStatusLabel(order.status),
                      color: order.status == OrderStatus.purchaseFailed
                          ? Theme.of(context).colorScheme.error
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderVoucherTile extends StatelessWidget {
  const _OrderVoucherTile({required this.voucher});

  final Voucher voucher;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        HapticFeedback.selectionClick();
        context.push('/vouchers/${voucher.id}');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            ProductImage(imageUrl: voucher.productImageUrl, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    voucher.productName,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(money(voucher.amount, voucher.currency)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
