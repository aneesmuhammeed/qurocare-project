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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 260,
          crossAxisSpacing: 20,
          mainAxisSpacing: 24,
          mainAxisExtent: 320,
        ),
        itemCount: 8,
        itemBuilder: (_, __) => _shimmerCard(_buildGridSkeleton()),
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      itemCount: 6,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: IntrinsicHeight(
          child: _shimmerCard(_buildListSkeleton()),
        ),
      ),
    );
  }

  Widget _shimmerCard(Widget child) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceVariant,
      highlightColor: Colors.white,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppColors.premiumShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: child,
        ),
      ),
    );
  }

  Widget _buildGridSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            color: Colors.white,
          ),
        ),
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _bar(60, 12),
              const SizedBox(height: 12),
              _bar(double.infinity, 14),
              const SizedBox(height: 6),
              _bar(120, 14),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _bar(80, 20),
                  _bar(40, 16),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildListSkeleton() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 140,
          child: Container(color: Colors.white),
        ),
        Expanded(
          child: Container(
            color: AppColors.surface,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(60, 12),
                    const SizedBox(height: 12),
                    _bar(double.infinity, 14),
                    const SizedBox(height: 6),
                    _bar(140, 14),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _bar(80, 20),
                    _bar(40, 16),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _bar(double width, double height) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.0),
      ),
    );
  }
}
