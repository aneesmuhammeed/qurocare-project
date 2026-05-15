import 'dart:ui';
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
      extendBodyBehindAppBar: true,
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            _buildAppBar(context),
            _buildHeader(),
            _buildSearchBar(),
            _buildCategoryBar(),
            _buildActiveFilterRow(),
            _buildBody(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.background.withOpacity(0.85),
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(color: Colors.transparent),
        ),
      ),
      actions: [
        Consumer<ProductProvider>(
          builder: (_, provider, __) {
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      provider.viewMode == ViewMode.grid
                          ? Icons.view_list_rounded
                          : Icons.grid_view_rounded,
                      color: AppColors.onSurface,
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
                        icon: const Icon(Icons.sort_rounded, color: AppColors.onSurface),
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
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Discover',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                color: AppColors.onSurface,
                letterSpacing: -1.5,
              ),
            ),
            Text(
              'Premium selections for you.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        child: Consumer<ProductProvider>(
          builder: (_, provider, __) {
            return Hero(
              tag: 'search_bar',
              child: Material(
                color: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    boxShadow: AppColors.premiumShadow,
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: provider.setQuery,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      hintText: 'Search the collection...',
                      hintStyle: const TextStyle(fontWeight: FontWeight.w400),
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 16, right: 8),
                        child: Icon(Icons.search_rounded, color: AppColors.primary),
                      ),
                      prefixIconConstraints: const BoxConstraints(minWidth: 40),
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
                  ),
                ),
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
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
              itemCount: cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = cats[i];
                final isSelected = provider.category == cat;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  child: ChoiceChip(
                    label: Text(cat == 'All' ? 'All' : Formatters.category(cat)),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) provider.setCategory(cat);
                    },
                    backgroundColor: AppColors.surface,
                    selectedColor: AppColors.onSurface,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                    elevation: isSelected ? 4 : 0,
                    pressElevation: 0,
                    side: BorderSide(
                      color: isSelected ? Colors.transparent : AppColors.divider,
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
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
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            child: Row(
              children: [
                Text(
                  '${provider.filteredCount} results',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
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
                ? _buildGrid(provider.products)
                : _buildList(provider.products);
        }
      },
    );
  }

  Widget _buildGrid(List<Product> products) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 260,
          crossAxisSpacing: 20,
          mainAxisSpacing: 24,
          mainAxisExtent: 320,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, i) => _StaggeredItem(
            index: i,
            child: ProductCard(
              product: products[i],
              index: i,
              viewMode: ViewMode.grid,
            ),
          ),
          childCount: products.length,
        ),
      ),
    );
  }

  Widget _buildList(List<Product> products) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, i) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: _StaggeredItem(
              index: i,
              child: ProductCard(
                product: products[i],
                index: i,
                viewMode: ViewMode.list,
              ),
            ),
          ),
          childCount: products.length,
        ),
      ),
    );
  }
}

class _StaggeredItem extends StatelessWidget {
  final int index;
  final Widget child;

  const _StaggeredItem({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    final staggerDelay = (index * 50).clamp(0, 500).toDouble();
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600 + staggerDelay.toInt()),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
