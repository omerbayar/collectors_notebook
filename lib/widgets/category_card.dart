import 'package:flutter/material.dart';

import '../models/category.dart';
import '../theme/app_colors.dart';

/// Ana ekran ve Kategoriler sekmesindeki kategori kartı — beyaz yüzey ve
/// kategori tonunda kare bir ikon rozeti (gradyan yok).
class CategoryCard extends StatelessWidget {
  final CollectionCategory category;
  final int itemCount;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.itemCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final tone = category.toneFor(theme.brightness);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.separator, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(category.icon, color: tone, size: 20),
            ),
            const SizedBox(height: 16),
            Text(
              category.label,
              style: theme.textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '$itemCount ürün',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
