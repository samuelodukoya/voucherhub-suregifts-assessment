import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/di/service_locator.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/state_widgets.dart';
import '../../data/models.dart';
import '../catalog/catalog_cubit.dart';
import 'voucher_cubit.dart';

class VoucherDetailPage extends StatelessWidget {
  const VoucherDetailPage({super.key, required this.voucherId});

  final int voucherId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<VoucherDetailCubit>()..load(voucherId),
      child: _VoucherDetailView(voucherId: voucherId),
    );
  }
}

class _VoucherDetailView extends StatelessWidget {
  const _VoucherDetailView({required this.voucherId});

  final int voucherId;

  Future<void> _copy(BuildContext context, String value) async {
    if (value.trim().isEmpty) return;
    HapticFeedback.selectionClick();
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Copied.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voucher details')),
      body: BlocBuilder<VoucherDetailCubit, VoucherDetailState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading) {
            return const AppLoading(label: 'Loading voucher');
          }
          if (state.status == LoadStatus.error || state.voucher == null) {
            return AppErrorState(
              message: state.errorMessage ?? 'Voucher could not be loaded.',
              onRetry: () => context.read<VoucherDetailCubit>().load(voucherId),
            );
          }

          final voucher = state.voucher!;
          final product = state.product;
          final operations = state.operations.isEmpty
              ? voucher.derivedOperations
              : state.operations;
          return ResponsiveBody(
            padding: EdgeInsets.zero,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        ProductImage(
                          imageUrl: voucher.productImageUrl,
                          size: 82,
                          borderRadius: 10,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                voucher.productName,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 8),
                              Text(money(voucher.amount, voucher.currency)),
                              const SizedBox(height: 6),
                              StatusPill(
                                icon: voucher.hasRedeemableCode
                                    ? Icons.verified_outlined
                                    : Icons.hourglass_top_outlined,
                                label: voucher.hasRedeemableCode
                                    ? 'Ready to redeem'
                                    : 'Processing',
                                color: voucher.hasRedeemableCode
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.tertiary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Redeemable values',
                  child: Column(
                    children: [
                      InfoRow(
                        label: 'Code',
                        value: fallback(voucher.voucherCode),
                        trailing: _CopyButton(
                          onPressed: voucher.voucherCode.isEmpty
                              ? null
                              : () => _copy(context, voucher.voucherCode),
                        ),
                      ),
                      InfoRow(
                        label: 'PIN',
                        value: fallback(voucher.pin),
                        trailing: _CopyButton(
                          onPressed: voucher.pin.isEmpty
                              ? null
                              : () => _copy(context, voucher.pin),
                        ),
                      ),
                      InfoRow(
                        label: 'Serial',
                        value: fallback(voucher.serialNumber),
                        trailing: _CopyButton(
                          onPressed: voucher.serialNumber.isEmpty
                              ? null
                              : () => _copy(context, voucher.serialNumber),
                        ),
                      ),
                      InfoRow(
                        label: 'Expiry',
                        value: dateLabel(voucher.expiryDate),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Order tracking',
                  child: Column(
                    children: [
                      InfoRow(
                        label: 'Order ID',
                        value: voucher.orderId.toString(),
                      ),
                      InfoRow(
                        label: 'Provider order',
                        value: fallback(voucher.suregiftsOrderId),
                      ),
                      InfoRow(
                        label: 'Provider voucher',
                        value: fallback(voucher.suregiftsVoucherId),
                      ),
                      InfoRow(
                        label: 'Created',
                        value: dateLabel(voucher.createdAtUtc),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Voucher operations',
                  child: Column(
                    children: operations
                        .map(
                          (operation) => _TimelineRow(
                            icon: _operationIcon(operation),
                            title: operation.title,
                            subtitle: _operationSubtitle(operation),
                          ),
                        )
                        .toList(),
                  ),
                ),
                if (product != null &&
                    product.redemptionDetails.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SectionCard(
                    title: 'Redemption instructions',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: product.redemptionDetails.map((detail) {
                        final uri = Uri.tryParse(detail);
                        final canLaunch = uri != null && uri.hasScheme;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: canLaunch
                              ? InkWell(
                                  onTap: () => launchUrl(uri),
                                  child: Text(
                                    detail,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                )
                              : Text(detail),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Copy',
      onPressed: onPressed,
      icon: const Icon(Icons.copy),
    );
  }
}

IconData _operationIcon(VoucherOperation operation) {
  final value = '${operation.title} ${operation.status}'.toLowerCase();
  if (operation.isFailure) return Icons.error_outline;
  if (value.contains('processing') || value.contains('pending')) {
    return Icons.hourglass_top_outlined;
  }
  if (value.contains('delivered') || value.contains('successful')) {
    return Icons.verified_outlined;
  }
  return Icons.shopping_bag_outlined;
}

String _operationSubtitle(VoucherOperation operation) {
  final parts = <String>[];
  final date = dateLabel(operation.occurredAt);
  if (date != 'Not available') parts.add(date);
  if (operation.details.trim().isNotEmpty) {
    parts.add(operation.details.trim());
  }
  return parts.isEmpty ? fallback(operation.status) : parts.join(' - ');
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
