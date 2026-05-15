import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_theme.dart';
import '../constants/app_constants.dart';

class SortBottomSheet extends StatelessWidget {
  const SortBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => const SortBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Sort By',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    if (provider.sort != SortOption.featured)
                      TextButton(
                        onPressed: () {
                          provider.setSort(SortOption.featured);
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Reset'),
                      ),
                  ],
                ),
              ),
              const Divider(),
              ...SortOption.values.map((opt) {
                final isSelected = provider.sort == opt;
                return RadioListTile<SortOption>(
                  value: opt,
                  groupValue: provider.sort,
                  onChanged: (value) {
                    if (value != null) {
                      provider.setSort(value);
                      Navigator.pop(context);
                    }
                  },
                  title: Text(
                    opt.label,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: AppColors.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    opt.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  activeColor: AppColors.primary,
                  controlAffinity: ListTileControlAffinity.trailing,
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
