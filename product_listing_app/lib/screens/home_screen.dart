import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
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

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _showFab = false;
  bool _isRetrying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
    _scrollCtrl.addListener(() {
      final show = _scrollCtrl.offset > 300;
      if (show != _showFab) setState(() => _showFab = show);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _retry() async {
    setState(() => _isRetrying = true);
    await context.read<ProductProvider>().loadProducts();
    if (mounted) setState(() => _isRetrying = false);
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
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            _AppHeader(
              searchCtrl: _searchCtrl,
              onSort: () => SortBottomSheet.show(context),
            ),
            _CategoryBar(),
            _ActiveFilterRow(),
            Expanded(child: _Body(
              scrollCtrl: _scrollCtrl,
              onRefresh: _refresh,
              onRetry: _retry,
              isRetrying: _isRetrying,
            )),
          ],
        ),
      ),
      floatingActionButton: _showFab
          ? FloatingActionButton.small(
              onPressed: () => _scrollCtrl.animateTo(
                0,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
              ),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.keyboard_arrow_up_rounded,
                  color: Colors.white),
            )
          : null,
    );
  }
}

// ─── App Header ───────────────────────────────────────────────────────────────
class _AppHeader extends StatelessWidget {
  final TextEditingController searchCtrl;
  final VoidCallback onSort;

  const _AppHeader({required this.searchCtrl, required this.onSort});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(builder: (context, provider, _) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (r) =>
                              AppColors.brandGradient.createShader(r),
                          child: const Text(
                            AppConstants.appName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius:
                                BorderRadius.circular(AppRadius.full),
                          ),
                          child: const Text(
                            'STORE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      provider.state == LoadState.loaded
                          ? '${provider.filteredCount} of ${provider.totalCount} products'
                          : 'Fetching products…',
                      style: const TextStyle(
                          color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
                const Spacer(),
                // View mode toggle
                _ViewModeToggle(),
                const SizedBox(width: 8),
                // Sort button
                _IconBtn(
                  icon: Icons.sort_rounded,
                  badge: provider.sort != SortOption.featured,
                  onTap: onSort,
                  tooltip: 'Sort',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // Search bar
            _SearchBar(controller: searchCtrl, provider: provider),
          ],
        ),
      );
    });
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ProductProvider provider;

  const _SearchBar({required this.controller, required this.provider});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: provider.setQuery,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
      decoration: InputDecoration(
        hintText: 'Search products, categories…',
        hintStyle:
            const TextStyle(color: AppColors.textHint, fontSize: 15),
        prefixIcon: const Icon(Icons.search_rounded,
            color: AppColors.textMuted, size: 22),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close_rounded,
                    color: AppColors.textMuted, size: 20),
                onPressed: () {
                  controller.clear();
                  provider.setQuery('');
                },
              )
            : null,
      ),
    );
  }
}

class _ViewModeToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(builder: (_, provider, __) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ModeBtn(
              icon: Icons.grid_view_rounded,
              active: provider.viewMode == ViewMode.grid,
              onTap: () => provider.setViewMode(ViewMode.grid),
            ),
            _ModeBtn(
              icon: Icons.view_list_rounded,
              active: provider.viewMode == ViewMode.list,
              onTap: () => provider.setViewMode(ViewMode.list),
            ),
          ],
        ),
      );
    });
  }
}

class _ModeBtn extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _ModeBtn({required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(icon,
            color: active ? AppColors.primary : AppColors.textMuted,
            size: 18),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final bool badge;
  final VoidCallback onTap;
  final String tooltip;

  const _IconBtn({
    required this.icon,
    required this.onTap,
    this.badge = false,
    this.tooltip = '',
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: Colors.white10),
              ),
              child: Icon(icon, color: AppColors.textSecondary, size: 20),
            ),
            if (badge)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Category Bar ─────────────────────────────────────────────────────────────
class _CategoryBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(builder: (_, provider, __) {
      if (provider.state != LoadState.loaded) return const SizedBox.shrink();
      final cats = provider.categories;
      final counts = provider.categoryCounts;

      return SizedBox(
        height: 44,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, 4),
          itemCount: cats.length,
          itemBuilder: (_, i) {
            final cat = cats[i];
            final isSelected = provider.category == cat;
            final count = counts[cat] ?? 0;

            return GestureDetector(
              onTap: () => provider.setCategory(cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.primaryGradient : null,
                  color: isSelected ? null : AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : Colors.white10,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          )
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cat == 'All' ? 'All' : Formatters.category(cat),
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.25)
                            : AppColors.textHint.withOpacity(0.3),
                        borderRadius:
                            BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }
}

// ─── Active Filter Row ────────────────────────────────────────────────────────
class _ActiveFilterRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(builder: (_, provider, __) {
      if (!provider.hasActiveFilters) return const SizedBox.shrink();
      return Padding(
        padding:
            const EdgeInsets.fromLTRB(AppSpacing.md, 6, AppSpacing.md, 0),
        child: Row(
          children: [
            const Icon(Icons.filter_alt_rounded,
                color: AppColors.primary, size: 14),
            const SizedBox(width: 6),
            Text(
              '${provider.filteredCount} results',
              style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 6),
            if (provider.sort != SortOption.featured) ...[
              _FilterChip(label: provider.sort.label),
              const SizedBox(width: 6),
            ],
            const Spacer(),
            GestureDetector(
              onTap: () {
                provider.clearFilters();
              },
              child: const Text(
                'Clear all',
                style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  const _FilterChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: const TextStyle(
            color: AppColors.primary,
            fontSize: 10,
            fontWeight: FontWeight.w600),
      ),
    );
  }
}

// ─── Body ─────────────────────────────────────────────────────────────────────
class _Body extends StatelessWidget {
  final ScrollController scrollCtrl;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onRetry;
  final bool isRetrying;

  const _Body({
    required this.scrollCtrl,
    required this.onRefresh,
    required this.onRetry,
    required this.isRetrying,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(builder: (_, provider, __) {
      switch (provider.state) {
        case LoadState.initial:
        case LoadState.loading:
          return SingleChildScrollView(
            child: ShimmerGrid(viewMode: provider.viewMode),
          );
        case LoadState.error:
          return AppErrorWidget(
            message: provider.error,
            onRetry: onRetry,
            isRetrying: isRetrying,
          );
        case LoadState.loaded:
          if (provider.products.isEmpty) {
            return EmptyStateWidget(onClearFilters: provider.clearFilters);
          }
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.bgSurface,
            onRefresh: onRefresh,
            child: provider.viewMode == ViewMode.grid
                ? _GridView(
                    provider: provider, scrollCtrl: scrollCtrl)
                : _ListView(
                    provider: provider, scrollCtrl: scrollCtrl),
          );
      }
    });
  }
}

class _GridView extends StatelessWidget {
  final ProductProvider provider;
  final ScrollController scrollCtrl;
  const _GridView({required this.provider, required this.scrollCtrl});

  @override
  Widget build(BuildContext context) {
    final cols = _columnCount(context);
    return GridView.builder(
      controller: scrollCtrl,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.sm, AppSpacing.md, 80),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        childAspectRatio: 0.68,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: provider.products.length,
      itemBuilder: (_, i) => ProductCard(
        product: provider.products[i],
        index: i,
        viewMode: ViewMode.grid,
      ),
    );
  }

  int _columnCount(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w >= 1400) return 6;
    if (w >= 1100) return 5;
    if (w >= 800) return 4;
    if (w >= 600) return 3;
    return 2;
  }
}

class _ListView extends StatelessWidget {
  final ProductProvider provider;
  final ScrollController scrollCtrl;
  const _ListView({required this.provider, required this.scrollCtrl});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: scrollCtrl,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.sm, AppSpacing.md, 80),
      itemCount: provider.products.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => ProductCard(
        product: provider.products[i],
        index: i,
        viewMode: ViewMode.list,
      ),
    );
  }
}
