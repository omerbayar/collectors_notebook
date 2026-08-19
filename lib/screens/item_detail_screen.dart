import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/collection_repository.dart';
import '../models/category.dart';
import '../models/collection_item.dart';
import '../theme/app_colors.dart';
import '../widgets/ios_sheets.dart';
import '../widgets/inset_group.dart';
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
    final colors = context.appColors;
    final category = CollectionCategory.byId(item.categoryId);
    final tone = category.toneFor(theme.brightness);
    final currency = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);
    final dateFormat = DateFormat('d MMMM yyyy', 'tr_TR');

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
            stretch: true,
            pinned: true,
            backgroundColor: colors.canvas,
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
              child: const Icon(CupertinoIcons.back),
            ),
            actions: [
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () async {
                  HapticFeedback.lightImpact();
                  await widget.repository.toggleFavorite(item);
                  setState(() {});
                },
                child: Icon(
                  item.isFavorite ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                  color: colors.accent,
                ),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => _handleMenu(context, item),
                child: Icon(CupertinoIcons.ellipsis_circle, color: colors.accent),
              ),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Hero(
                tag: 'item-image-${item.id}',
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (item.imagePath != null)
                      Image.file(File(item.imagePath!), fit: BoxFit.cover)
                    else
                      Container(
                        color: tone.withValues(alpha: 0.16),
                        child: Center(child: Icon(category.icon, size: 72, color: tone)),
                      ),
                    if (item.imagePath != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 96,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.35)],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _CategoryPill(category: category, tone: tone),
                      if (item.isWishlist) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: colors.groupedCanvas,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: colors.separator, width: 0.5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(CupertinoIcons.bookmark_fill, size: 13, color: colors.inkSecondary),
                              const SizedBox(width: 5),
                              Text('İstek listesi', style: theme.textTheme.labelLarge?.copyWith(color: colors.inkSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(item.name, style: theme.textTheme.headlineMedium),
                  if (item.brand?.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.brand!,
                      style: theme.textTheme.bodyLarge?.copyWith(color: colors.inkSecondary),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: InsetSection(
              children: [
                InsetRow(label: 'Kategori', value: category.label),
                InsetRow(label: 'Adet', value: '${item.quantity}'),
                InsetRow(
                  label: 'Değer',
                  value: item.value != null ? currency.format(item.value) : '—',
                  valueColor: item.value != null ? colors.accent : null,
                ),
                InsetRow(label: 'Durum', value: item.condition.label),
                InsetRow(
                  label: 'Edinme tarihi',
                  value: item.acquiredDate != null ? dateFormat.format(item.acquiredDate!) : '—',
                ),
              ],
            ),
          ),
          if (item.notes?.isNotEmpty == true)
            SliverToBoxAdapter(
              child: InsetSection(
                title: 'Notlar',
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(item.notes!, style: theme.textTheme.bodyLarge),
                  ),
                ],
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, MediaQuery.paddingOf(context).bottom + 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    HapticFeedback.lightImpact();
                    await widget.repository.toggleWishlist(item);
                    setState(() {});
                  },
                  icon: Icon(item.isWishlist ? CupertinoIcons.bookmark_fill : CupertinoIcons.bookmark),
                  label: Text(item.isWishlist ? 'İstek listesinden çıkar' : 'İstek listesine ekle'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleMenu(BuildContext context, CollectionItem item) async {
    final index = await showIosActionSheet(
      context,
      actions: const [('Düzenle', false), ('Sil', true)],
    );
    if (index == null || !context.mounted) return;
    if (index == 0) {
      await Navigator.of(context).push(
        CupertinoPageRoute(
          fullscreenDialog: true,
          builder: (_) => AddEditItemScreen(repository: widget.repository, editingItem: item),
        ),
      );
      if (mounted) setState(() {});
    } else {
      final confirm = await showIosDeleteConfirm(
        context,
        title: 'Ürünü sil',
        message: '"${item.name}" koleksiyondan kalıcı olarak silinecek. Emin misin?',
      );
      if (confirm == true) {
        HapticFeedback.heavyImpact();
        await widget.repository.deleteItem(item.id);
        if (context.mounted) Navigator.of(context).pop();
      }
    }
  }
}

class _CategoryPill extends StatelessWidget {
  final CollectionCategory category;
  final Color tone;
  const _CategoryPill({required this.category, required this.tone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 14, color: tone),
          const SizedBox(width: 6),
          Text(
            category.label,
            style: TextStyle(color: tone, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
