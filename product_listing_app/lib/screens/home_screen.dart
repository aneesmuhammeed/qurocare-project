import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../constants/app_constants.dart';
import '../utils/formatters.dart';
import '../widgets/product_card.dart';
import '../widgets/shimmer_grid.dart';
import '../widgets/app_error_widget.dart';
import '../widgets/sort_bottom_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    _searchCtrl.clear();
    context.read<ProductProvider>()
      ..clearFilters()
      ..loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            slivers: [
              _buildAppBar(context),
              _buildSearchBar(),
              _buildCategoryBar(),
              _buildActiveFilterRow(),
              _buildBody(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      floating: true,
      snap: true,
      title: const Text(
        AppConstants.appName,
        style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      ),
      actions: [
        Consumer<ProductProvider>(
          builder: (_, provider, __) {
            return Row(
              children: [
                IconButton(
                  icon: Icon(
                    provider.viewMode == ViewMode.grid
                        ? Icons.view_list_rounded
                        : Icons.grid_view_rounded,
                  ),
                  onPressed: () {
                    provider.setViewMode(
                      provider.viewMode == ViewMode.grid
                          ? ViewMode.list
                          : ViewMode.grid,
                    );
                  },
                  tooltip: 'Toggle View',
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.sort_rounded),
                      onPressed: () => SortBottomSheet.show(context),
                      tooltip: 'Sort',
                    ),
                    if (provider.sort != SortOption.featured)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
        child: Consumer<ProductProvider>(
          builder: (_, provider, __) {
            return TextField(
              controller: _searchCtrl,
              onChanged: provider.setQuery,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 20),
                        onPressed: () {
                          _searchCtrl.clear();
                          provider.setQuery('');
                        },
                      )
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategoryBar() {
    return SliverToBoxAdapter(
      child: Consumer<ProductProvider>(
        builder: (_, provider, __) {
          if (provider.state != LoadState.loaded) return const SizedBox.shrink();
          final cats = provider.categories;

          return SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = cats[i];
                final isSelected = provider.category == cat;

                return ChoiceChip(
                  label: Text(cat == 'All' ? 'All' : Formatters.category(cat)),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) provider.setCategory(cat);
                  },
                  showCheckmark: false,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveFilterRow() {
    return SliverToBoxAdapter(
      child: Consumer<ProductProvider>(
        builder: (_, provider, __) {
          if (!provider.hasActiveFilters || provider.state != LoadState.loaded) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: Row(
              children: [
                Text(
                  '${provider.filteredCount} results',
                  style: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (provider.sort != SortOption.featured)
                  Chip(
                    label: Text(provider.sort.label, style: const TextStyle(fontSize: 11)),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onDeleted: () => provider.setSort(SortOption.featured),
                  ),
                if (provider.sort != SortOption.featured) const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    _searchCtrl.clear();
                    provider.clearFilters();
                  },
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: AppColors.error,
                  ),
                  child: const Text('Clear All'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<ProductProvider>(
      builder: (_, provider, __) {
        switch (provider.state) {
          case LoadState.initial:
          case LoadState.loading:
            return SliverToBoxAdapter(
              child: ShimmerGrid(viewMode: provider.viewMode),
            );
          case LoadState.error:
            return SliverFillRemaining(
              hasScrollBody: false,
              child: AppErrorWidget(
                message: provider.error,
                onRetry: () => provider.loadProducts(),
              ),
            );
          case LoadState.loaded:
            if (provider.products.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateWidget(
                  onClearFilters: () {
                    _searchCtrl.clear();
                    provider.clearFilters();
                  },
                ),
              );
            }
            return provider.viewMode == ViewMode.grid
                ? _buildGrid(provider.products, context)
                : _buildList(provider.products);
        }
      },
    );
  }

  Widget _buildGrid(List<Product> products, BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    int cols = 2;
    if (w >= 1400) {
      cols = 6;
    } else if (w >= 1100) {
      cols = 5;
    } else if (w >= 800) {
      cols = 4;
    } else if (w >= 600) {
      cols = 3;
    }

    return SliverPadding(
      padding: const EdgeInsets.all(AppSpacing.md),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: 280, // Fixed height to prevent overflow
        ),
        delegate: SliverChildBuilderDelegate(
          (_, i) => ProductCard(
            product: products[i],
            index: i,
            viewMode: ViewMode.grid,
          ),
          childCount: products.length,
        ),
      ),
    );
  }

  Widget _buildList(List<Product> products) {
    return SliverPadding(
      padding: const EdgeInsets.all(AppSpacing.md),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, i) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ProductCard(
              product: products[i],
              index: i,
              viewMode: ViewMode.list,
            ),
          ),
          childCount: products.length,
        ),
      ),
    );
  }
}
