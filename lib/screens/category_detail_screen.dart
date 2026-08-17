import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/collection_repository.dart';
import '../models/category.dart';
import '../models/collection_item.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_card.dart';
import '../widgets/search_field.dart';
import 'add_edit_item_screen.dart';
import 'item_detail_screen.dart';

enum _StatusFilter { all, owned, wishlist, favorite }

/// Bir kategoriye ait tüm ürünleri arama ve durum filtreleriyle listeler.
class CategoryDetailScreen extends StatefulWidget {
  final CollectionRepository repository;
  final CollectionCategory category;

  const CategoryDetailScreen({super.key, required this.repository, required this.category});

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  _StatusFilter _filter = _StatusFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CollectionItem> _filtered() {
    var items = widget.repository.itemsByCategory(widget.category.id);
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      items = items
          .where((i) =>
              i.name.toLowerCase().contains(q) ||
              (i.brand?.toLowerCase().contains(q) ?? false))
          .toList();
    }
    switch (_filter) {
      case _StatusFilter.owned:
        items = items.where((i) => !i.isWishlist).toList();
        break;
      case _StatusFilter.wishlist:
        items = items.where((i) => i.isWishlist).toList();
        break;
      case _StatusFilter.favorite:
        items = items.where((i) => i.isFavorite).toList();
        break;
      case _StatusFilter.all:
        break;
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.label),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddEditItemScreen(
                repository: widget.repository,
                initialCategoryId: widget.category.id,
              ),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ekle'),
      ),
      body: ValueListenableBuilder(
        valueListenable: widget.repository.box.listenable(),
        builder: (context, Box<Map> box, _) {
          final items = _filtered();
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SearchField(
                        controller: _searchController,
                        hintText: '${widget.category.label} içinde ara...',
                        onChanged: (v) => setState(() => _query = v),
                      ),
                      const SizedBox(height: 14),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _filterChip('Tümü', _StatusFilter.all),
                            const SizedBox(width: 8),
                            _filterChip('Sahip olunan', _StatusFilter.owned),
                            const SizedBox(width: 8),
                            _filterChip('İstek listesi', _StatusFilter.wishlist),
                            const SizedBox(width: 8),
                            _filterChip('Favoriler', _StatusFilter.favorite),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: widget.category.icon,
                    title: 'Henüz ürün yok',
                    message: '"${widget.category.label}" kategorisinde bu filtreye uyan ürün bulunamadı.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = items[index];
                        return ItemCard(
                          item: item,
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ItemDetailScreen(
                                  repository: widget.repository,
                                  itemId: item.id,
                                ),
                              ),
                            );
                            if (mounted) setState(() {});
                          },
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _filterChip(String label, _StatusFilter value) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = value),
    );
  }
}
