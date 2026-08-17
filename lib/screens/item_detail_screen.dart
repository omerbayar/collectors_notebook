import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/collection_repository.dart';
import '../models/category.dart';
import '../models/collection_item.dart';
import 'add_edit_item_screen.dart';

/// Tek bir koleksiyon ürününün tüm detaylarını gösteren ekran.
class ItemDetailScreen extends StatefulWidget {
  final CollectionRepository repository;
  final String itemId;

  const ItemDetailScreen({super.key, required this.repository, required this.itemId});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final item = widget.repository.getById(widget.itemId);
    if (item == null) {
      return const Scaffold(body: Center(child: Text('Ürün bulunamadı')));
    }

    final theme = Theme.of(context);
    final category = CollectionCategory.byId(item.categoryId);
    final currency = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);
    final dateFormat = DateFormat('d MMMM yyyy', 'tr_TR');

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: theme.colorScheme.surface,
            actions: [
              IconButton(
                icon: Icon(
                  item.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: item.isFavorite ? Colors.redAccent : null,
                ),
                onPressed: () async {
                  await widget.repository.toggleFavorite(item);
                  setState(() {});
                },
              ),
              PopupMenuButton<String>(
                onSelected: (value) => _handleMenu(context, value, item),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Düzenle')),
                  PopupMenuItem(value: 'delete', child: Text('Sil')),
                ],
              ),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'item-image-${item.id}',
                child: item.imagePath != null
                    ? Image.file(File(item.imagePath!), fit: BoxFit.cover)
                    : Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: category.gradient,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Center(
                          child: Icon(category.icon, size: 72, color: Colors.white.withValues(alpha: 0.9)),
                        ),
                      ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _CategoryPill(category: category),
                      if (item.isWishlist) ...[
                        const SizedBox(width: 8),
                        Chip(
                          avatar: const Icon(Icons.bookmark_rounded, size: 16),
                          label: const Text('İstek listesi'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(item.name, style: theme.textTheme.headlineSmall),
                  if (item.brand?.isNotEmpty == true) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.brand!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.inventory_2_rounded,
                          label: 'Adet',
                          value: '${item.quantity}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.payments_rounded,
                          label: 'Değer',
                          value: item.value != null ? currency.format(item.value) : '—',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.verified_rounded,
                          label: 'Durum',
                          value: item.condition.label,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.event_rounded,
                          label: 'Edinme tarihi',
                          value: item.acquiredDate != null
                              ? dateFormat.format(item.acquiredDate!)
                              : '—',
                        ),
                      ),
                    ],
                  ),
                  if (item.notes?.isNotEmpty == true) ...[
                    const SizedBox(height: 24),
                    Text('Notlar', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Text(item.notes!, style: theme.textTheme.bodyMedium),
                  ],
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await widget.repository.toggleWishlist(item);
                            setState(() {});
                          },
                          icon: Icon(
                            item.isWishlist ? Icons.bookmark_remove_rounded : Icons.bookmark_add_rounded,
                          ),
                          label: Text(item.isWishlist ? 'İstek listesinden çıkar' : 'İstek listesine ekle'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleMenu(BuildContext context, String value, CollectionItem item) async {
    if (value == 'edit') {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AddEditItemScreen(repository: widget.repository, editingItem: item),
        ),
      );
      if (mounted) setState(() {});
    } else if (value == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Ürünü sil'),
          content: Text('"${item.name}" koleksiyondan kalıcı olarak silinecek. Emin misin?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Sil'),
            ),
          ],
        ),
      );
      if (confirm == true) {
        await widget.repository.deleteItem(item.id);
        if (context.mounted) Navigator.of(context).pop();
      }
    }
  }
}

class _CategoryPill extends StatelessWidget {
  final CollectionCategory category;
  const _CategoryPill({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: category.gradient),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            category.label,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.titleSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
