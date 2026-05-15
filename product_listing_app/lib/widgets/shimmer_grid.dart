import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';
import '../constants/app_constants.dart';

class ShimmerGrid extends StatelessWidget {
  final ViewMode viewMode;
  const ShimmerGrid({super.key, this.viewMode = ViewMode.grid});

  @override
  Widget build(BuildContext context) {
    return viewMode == ViewMode.grid ? _buildGrid(context) : _buildList();
  }

  Widget _buildGrid(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _columnCount(context),
        childAspectRatio: 0.7,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 8,
      itemBuilder: (_, __) => _shimmerCard(_buildGridSkeleton()),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 6,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _shimmerCard(_buildListSkeleton()),
      ),
    );
  }

  Widget _shimmerCard(Widget child) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: child,
      ),
    );
  }

  Widget _buildGridSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Image area
        AspectRatio(
          aspectRatio: 1.05,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.shimmerHighlight,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
            ),
          ),
        ),
        // Content
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _bar(50, 8),
              const SizedBox(height: 8),
              _bar(double.infinity, 11),
              const SizedBox(height: 5),
              _bar(120, 11),
              const SizedBox(height: 10),
              _bar(70, 14),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildListSkeleton() {
    return SizedBox(
      height: 120,
      child: Row(
        children: [
          Container(
            width: 120,
            decoration: const BoxDecoration(
              color: AppColors.shimmerHighlight,
              borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(AppRadius.lg)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _bar(50, 8),
                  const SizedBox(height: 8),
                  _bar(double.infinity, 11),
                  const SizedBox(height: 5),
                  _bar(140, 11),
                  const SizedBox(height: 10),
                  _bar(70, 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(double width, double height) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.shimmerHighlight,
        borderRadius: BorderRadius.circular(AppRadius.xs),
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
