import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/collection_item.dart';
import '../theme/app_colors.dart';

/// Grid/liste görünümlerinde kullanılan ürün kartı. Fotoğraf varsa gösterir,
/// yoksa kategori tonunda düz bir yer tutucu çizer.
class ItemCard extends StatelessWidget {
  final CollectionItem item;
  final VoidCallback onTap;

  const ItemCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final category = CollectionCategory.byId(item.categoryId);
    final tone = category.toneFor(theme.brightness);
    final currency = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.separator, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.15,
              child: Hero(
                tag: 'item-image-${item.id}',
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (item.imagePath != null)
                      Image.file(File(item.imagePath!), fit: BoxFit.cover)
                    else
                      Container(
                        color: tone.withValues(alpha: 0.14),
                        child: Icon(category.icon, color: tone, size: 36),
                      ),
                    if (item.isWishlist)
                      const Positioned(
                        left: 8,
                        top: 8,
                        child: _Badge(icon: Icons.bookmark_rounded),
                      ),
                    if (item.isFavorite)
                      const Positioned(
                        right: 8,
                        top: 8,
                        child: _Badge(icon: Icons.favorite_rounded),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.brand?.isNotEmpty == true ? item.brand! : category.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(color: colors.inkSecondary),
                        ),
                      ),
                      if (item.value != null)
                        Text(
                          currency.format(item.value),
                          style: theme.textTheme.labelMedium?.copyWith(color: colors.accent),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;

  const _Badge({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 13),
    );
  }
}
