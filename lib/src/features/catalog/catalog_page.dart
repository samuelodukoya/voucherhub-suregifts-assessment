import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/state_widgets.dart';
import '../../data/models.dart';
import 'catalog_cubit.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProductsCubit>().load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SuregiftsProduct> _filter(List<SuregiftsProduct> products) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return products;
    return products.where((product) {
      final haystack = [
        product.name,
        product.description,
        product.categories.join(' '),
        product.stores.join(' '),
        product.countries.join(' '),
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandLogo(size: 32),
            SizedBox(width: 10),
            Text('SureGifts'),
          ],
        ),
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          if (state.status == LoadStatus.loading && state.products.isEmpty) {
            return const AppLoading(label: 'Loading gift cards');
          }

          if (state.status == LoadStatus.error && state.products.isEmpty) {
            return AppErrorState(
              message: state.errorMessage ?? 'Products could not be loaded.',
              onRetry: () => context.read<ProductsCubit>().load(force: true),
            );
          }

          final products = _filter(state.products);
          return RefreshIndicator(
            onRefresh: () => context.read<ProductsCubit>().load(force: true),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Search products, stores, categories',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                ),
                if (products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'No gift cards found',
                      message: _searchController.text.trim().isEmpty
                          ? 'Pull down to refresh the catalogue.'
                          : 'Try a different search term.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.crossAxisExtent;
                        final columns = width >= 900
                            ? 3
                            : width >= 620
                            ? 2
                            : 1;
                        if (columns == 1) {
                          return SliverList.builder(
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _ProductListTile(
                                  product: products[index],
                                ),
                              );
                            },
                          );
                        }
                        return SliverGrid.builder(
                          itemCount: products.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent: 174,
                              ),
                          itemBuilder: (context, index) {
                            return _ProductCard(product: products[index]);
                          },
                        );
                      },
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

class _ProductListTile extends StatelessWidget {
  const _ProductListTile({required this.product});

  final SuregiftsProduct product;

  @override
  Widget build(BuildContext context) {
    final range = amountOptionsLabel(
      denominations: product.denominations,
      minValue: product.minValue,
      maxValue: product.maxValue,
      currency: product.currency,
    );
    final subtitle = product.categories.isNotEmpty
        ? product.categories.take(2).join(' · ')
        : product.countries.take(2).join(' · ');

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () =>
            context.push('/products/${Uri.encodeComponent(product.code)}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ProductImage(imageUrl: product.imageUrl, size: 68),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.currency,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    if (subtitle.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      range,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final SuregiftsProduct product;

  @override
  Widget build(BuildContext context) {
    final range = amountOptionsLabel(
      denominations: product.denominations,
      minValue: product.minValue,
      maxValue: product.maxValue,
      currency: product.currency,
    );
    final subtitle = product.categories.isNotEmpty
        ? product.categories.take(2).join(' · ')
        : product.countries.take(2).join(' · ');

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () =>
            context.push('/products/${Uri.encodeComponent(product.code)}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ProductImage(imageUrl: product.imageUrl, size: 58),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          product.currency,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const Spacer(),
              if (subtitle.trim().isNotEmpty)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const SizedBox(height: 8),
              Text(
                range,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
