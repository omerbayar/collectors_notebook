import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/collection_item.dart';
import '../theme/app_colors.dart';

/// Liste görünümünde kullanılan ürün satırı — küçük kare fotoğraf/ikon,
/// başlık, alt bilgi ve sağda değer + gezinme oku.
class ItemRow extends StatelessWidget {
  final CollectionItem item;
  final VoidCallback onTap;

  const ItemRow({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final category = CollectionCategory.byId(item.categoryId);
    final currency = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);
    final tone = category.toneFor(theme.brightness);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: item.imagePath != null
                      ? Image.file(File(item.imagePath!), fit: BoxFit.cover)
                      : Container(
                          color: tone.withValues(alpha: 0.16),
                          child: Icon(category.icon, color: tone, size: 24),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.brand?.isNotEmpty == true ? item.brand! : category.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(color: colors.inkSecondary),
                          ),
                        ),
                        if (item.isFavorite) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.favorite_rounded, size: 13, color: colors.accent),
                        ],
                        if (item.isWishlist) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.bookmark_rounded, size: 13, color: colors.inkSecondary),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (item.value != null)
                Text(
                  currency.format(item.value),
                  style: theme.textTheme.labelLarge?.copyWith(color: colors.accent),
                ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 20, color: colors.inkSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
