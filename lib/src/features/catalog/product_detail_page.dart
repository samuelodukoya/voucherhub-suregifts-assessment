import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/service_locator.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/state_widgets.dart';
import '../../data/models.dart';
import '../cart/cart_cubit.dart';
import 'catalog_cubit.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.productCode});

  final String productCode;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductDetailCubit>()..load(productCode),
      child: _ProductDetailView(productCode: productCode),
    );
  }
}

class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView({required this.productCode});

  final String productCode;

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  final _amountController = TextEditingController();
  double? _selectedAmount;
  int _quantity = 1;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _syncInitialAmount(SuregiftsProduct product) {
    _selectedAmount ??= product.firstAllowedAmount;
    if (!product.hasFixedDenominations && _amountController.text.isEmpty) {
      final amount = product.firstAllowedAmount;
      if (amount != null) _amountController.text = amount.toStringAsFixed(0);
    }
  }

  double? _currentAmount(SuregiftsProduct product) {
    if (product.hasFixedDenominations) return _selectedAmount;
    return double.tryParse(_amountController.text.trim());
  }

  String? _amountError(SuregiftsProduct product, double? amount) {
    if (amount == null || amount <= 0) return 'Choose a valid amount.';
    if (product.hasFixedDenominations &&
        !product.denominations.contains(amount)) {
      return 'Choose one of the allowed denominations.';
    }
    if (!product.hasFixedDenominations) {
      if (product.minValue > 0 && amount < product.minValue) {
        return 'Amount is below the minimum value.';
      }
      if (product.maxValue > 0 && amount > product.maxValue) {
        return 'Amount is above the maximum value.';
      }
    }
    return null;
  }

  Future<void> _addToCart(SuregiftsProduct product) async {
    final amount = _currentAmount(product);
    final error = _amountError(product, amount);
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    HapticFeedback.mediumImpact();
    await context.read<CartCubit>().addItem(
      productCode: product.code,
      amount: amount!,
      quantity: _quantity,
    );

    if (!mounted) return;
    final cartState = context.read<CartCubit>().state;
    if (cartState.errorMessage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Added to cart.')));
      context.go('/cart');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(cartState.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gift card details')),
      body: BlocBuilder<ProductDetailCubit, ProductDetailState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading) {
            return const AppLoading(label: 'Loading product details');
          }
          if (state.status == LoadStatus.error || state.product == null) {
            return AppErrorState(
              message: state.errorMessage ?? 'Product details could not load.',
              onRetry: () =>
                  context.read<ProductDetailCubit>().load(widget.productCode),
            );
          }

          final product = state.product!;
          _syncInitialAmount(product);

          return Column(
            children: [
              Expanded(
                child: ResponsiveBody(
                  padding: EdgeInsets.zero,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ProductImage(
                                    imageUrl: product.imageUrl,
                                    size: 92,
                                    borderRadius: 10,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w900,
                                              ),
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: [
                                            Chip(label: Text(product.currency)),
                                            if (product.countries.isNotEmpty)
                                              Chip(
                                                label: Text(
                                                  product.countries.first,
                                                ),
                                              ),
                                            if (product
                                                .validity
                                                .label
                                                .isNotEmpty)
                                              Chip(
                                                label: Text(
                                                  product.validity.label,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (product.description.trim().isNotEmpty) ...[
                                const SizedBox(height: 16),
                                Text(product.description),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SectionCard(
                        title: 'Amount',
                        child: product.hasFixedDenominations
                            ? Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: product.denominations.map((amount) {
                                  final selected = _selectedAmount == amount;
                                  return ChoiceChip(
                                    label: Text(
                                      money(amount, product.currency),
                                    ),
                                    selected: selected,
                                    onSelected: (_) {
                                      HapticFeedback.selectionClick();
                                      setState(() => _selectedAmount = amount);
                                    },
                                  );
                                }).toList(),
                              )
                            : TextField(
                                controller: _amountController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  labelText: 'Amount',
                                  helperText: amountOptionsLabel(
                                    denominations: product.denominations,
                                    minValue: product.minValue,
                                    maxValue: product.maxValue,
                                    currency: product.currency,
                                  ),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                      ),
                      const SizedBox(height: 12),
                      SectionCard(
                        title: 'Quantity',
                        child: Row(
                          children: [
                            IconButton.filledTonal(
                              tooltip: 'Decrease quantity',
                              onPressed: _quantity <= 1
                                  ? null
                                  : () {
                                      HapticFeedback.selectionClick();
                                      setState(() => _quantity--);
                                    },
                              icon: const Icon(Icons.remove),
                            ),
                            SizedBox(
                              width: 72,
                              child: Center(
                                child: Text(
                                  _quantity.toString(),
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                            ),
                            IconButton.filledTonal(
                              tooltip: 'Increase quantity',
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                setState(() => _quantity++);
                              },
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ),
                      if (product.redemptionDetails.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SectionCard(
                          title: 'Redemption',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: product.redemptionDetails
                                .map(
                                  (detail) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Text(detail),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                      if (product.stores.isNotEmpty ||
                          product.categories.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SectionCard(
                          title: 'Merchant info',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (product.stores.isNotEmpty)
                                InfoRow(
                                  label: 'Stores',
                                  value: product.stores.join(', '),
                                ),
                              if (product.categories.isNotEmpty)
                                InfoRow(
                                  label: 'Categories',
                                  value: product.categories.join(', '),
                                ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              _AddToCartFooter(
                product: product,
                amount: _currentAmount(product),
                quantity: _quantity,
                onPressed: () => _addToCart(product),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AddToCartFooter extends StatelessWidget {
  const _AddToCartFooter({
    required this.product,
    required this.amount,
    required this.quantity,
    required this.onPressed,
  });

  final SuregiftsProduct product;
  final double? amount;
  final int quantity;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final amountLabel = amount == null
        ? 'Choose amount'
        : '${money(amount!, product.currency)} x $quantity';
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cartState) {
        final loading = cartState.isMutating;
        return ActionFooter(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      amountLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  Text(
                    amount == null
                        ? ''
                        : money(amount! * quantity, product.currency),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: loading ? null : onPressed,
                icon: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_shopping_cart),
                label: Text(loading ? 'Adding' : 'Add to cart'),
              ),
            ],
          ),
        );
      },
    );
  }
}
