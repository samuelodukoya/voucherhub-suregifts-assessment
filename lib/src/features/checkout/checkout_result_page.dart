import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/state_widgets.dart';
import '../../data/models.dart';
import 'checkout_cubit.dart';

class CheckoutResultPage extends StatelessWidget {
  const CheckoutResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CheckoutCubit>().state;
    final result = state.result;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout result')),
      body: result == null
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No checkout receipt',
              message: 'Complete checkout from your cart to see a receipt.',
              action: FilledButton.icon(
                onPressed: () => context.go('/cart'),
                icon: const Icon(Icons.shopping_cart),
                label: const Text('Open cart'),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ResponsiveBody(
                    padding: const EdgeInsets.all(16),
                    child: ListView(
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  result.isFailure
                                      ? Icons.error_outline
                                      : Icons.check_circle_outline,
                                  size: 48,
                                  color: result.isFailure
                                      ? Theme.of(context).colorScheme.error
                                      : Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  orderStatusLabel(result.status),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w900),
                                ),
                                if (result.failureReason.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(result.failureReason),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SectionCard(
                          title: 'Receipt',
                          child: Column(
                            children: [
                              InfoRow(
                                label: 'Order ID',
                                value: result.orderId.toString(),
                              ),
                              InfoRow(
                                label: 'Total',
                                value: money(
                                  result.totalAmount,
                                  result.currency,
                                ),
                              ),
                              InfoRow(
                                label: 'Payment ref',
                                value: fallback(result.paymentReference),
                              ),
                              InfoRow(
                                label: 'Provider order',
                                value: fallback(result.suregiftsOrderId),
                              ),
                              InfoRow(
                                label: 'Vouchers',
                                value: result.vouchers.length.toString(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                ActionFooter(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          context.go('/vouchers');
                        },
                        icon: const Icon(Icons.confirmation_number),
                        label: const Text('View vouchers'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          context.go('/catalog');
                        },
                        icon: const Icon(Icons.storefront),
                        label: const Text('Continue shopping'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
