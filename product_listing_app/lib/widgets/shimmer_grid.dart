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

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: 280,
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
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 6,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: SizedBox(
          height: 120,
          child: _shimmerCard(_buildListSkeleton()),
        ),
      ),
    );
  }

  Widget _shimmerCard(Widget child) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[200]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        child: child,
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
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _bar(50, 10),
              const SizedBox(height: 8),
              _bar(double.infinity, 12),
              const SizedBox(height: 6),
              _bar(120, 12),
              const SizedBox(height: 12),
              _bar(70, 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildListSkeleton() {
    return Row(
      children: [
        Container(
          width: 120,
          color: Colors.white,
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(50, 10),
                    const SizedBox(height: 8),
                    _bar(double.infinity, 12),
                    const SizedBox(height: 6),
                    _bar(140, 12),
                  ],
                ),
                _bar(70, 16),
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
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
    );
  }
}
