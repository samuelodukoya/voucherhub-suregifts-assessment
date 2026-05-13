import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/state_widgets.dart';
import '../../data/models.dart';
import '../catalog/catalog_cubit.dart';
import 'voucher_cubit.dart';

class VouchersPage extends StatefulWidget {
  const VouchersPage({super.key});

  @override
  State<VouchersPage> createState() => _VouchersPageState();
}

class _VouchersPageState extends State<VouchersPage> {
  @override
  void initState() {
    super.initState();
    context.read<VoucherListCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vouchers'),
        actions: [
          IconButton(
            tooltip: 'Refresh vouchers',
            onPressed: () => context.read<VoucherListCubit>().load(force: true),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<VoucherListCubit, VoucherListState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading && state.vouchers.isEmpty) {
            return const AppLoading(label: 'Loading vouchers');
          }
          if (state.status == LoadStatus.error && state.vouchers.isEmpty) {
            return AppErrorState(
              message: state.errorMessage ?? 'Vouchers could not be loaded.',
              onRetry: () => context.read<VoucherListCubit>().load(force: true),
            );
          }
          if (state.vouchers.isEmpty) {
            return EmptyState(
              icon: Icons.confirmation_number_outlined,
              title: 'No vouchers yet',
              message: 'Purchased vouchers will appear here after checkout.',
              action: FilledButton.icon(
                onPressed: () => context.go('/catalog'),
                icon: const Icon(Icons.storefront),
                label: const Text('Browse gift cards'),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<VoucherListCubit>().load(force: true),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.vouchers.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _VoucherTile(voucher: state.vouchers[index]),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _VoucherTile extends StatelessWidget {
  const _VoucherTile({required this.voucher});

  final Voucher voucher;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          HapticFeedback.selectionClick();
          context.push('/vouchers/${voucher.id}');
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ProductImage(imageUrl: voucher.productImageUrl, size: 60),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      voucher.productName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(money(voucher.amount, voucher.currency)),
                    const SizedBox(height: 4),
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
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
