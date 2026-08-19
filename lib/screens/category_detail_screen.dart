import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/app_settings.dart';
import '../data/collection_repository.dart';
import '../models/category.dart';
import '../models/collection_item.dart';
import '../models/list_options.dart';
import '../widgets/empty_state.dart';
import '../widgets/ios_nav_bar.dart';
import '../widgets/item_card.dart';
import '../widgets/item_row.dart';
import '../widgets/list_toolbar.dart';
import '../widgets/search_field.dart';
import '../widgets/swipe_actions.dart';
import 'add_edit_item_screen.dart';
import 'item_detail_screen.dart';

enum _StatusFilter { all, owned, wishlist, favorite }

/// Bir kategoriye ait tüm ürünleri arama, durum filtresi ve ızgara/liste
/// geçişiyle listeler.
class CategoryDetailScreen extends StatefulWidget {
  final CollectionRepository repository;
  final AppSettings settings;
  final CollectionCategory category;

  const CategoryDetailScreen({
    super.key,
    required this.repository,
    required this.settings,
    required this.category,
  });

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

  void _openDetail(CollectionItem item) async {
    await Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => ItemDetailScreen(repository: widget.repository, itemId: item.id),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: widget.repository.box.listenable(),
        builder: (context, Box<Map> box, _) {
          final filtered = _filtered();
          return CustomScrollView(
            slivers: [
              IosLargeTitleBar(
                title: widget.category.label,
                previousPageTitle: 'Kategoriler',
                trailing: IosNavAddButton(
                  onPressed: () => Navigator.of(context).push(
                    CupertinoPageRoute(
                      fullscreenDialog: true,
                      builder: (_) => AddEditItemScreen(
                        repository: widget.repository,
                        initialCategoryId: widget.category.id,
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SearchField(
                        controller: _searchController,
                        hintText: '${widget.category.label} içinde ara...',
                        onChanged: (v) => setState(() => _query = v),
                      ),
                      const SizedBox(height: 12),
                      CupertinoSlidingSegmentedControl<_StatusFilter>(
                        groupValue: _filter,
                        onValueChanged: (value) {
                          if (value == null) return;
                          setState(() => _filter = value);
                        },
                        children: const {
                          _StatusFilter.all: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            child: Text('Tümü', style: TextStyle(fontSize: 13)),
                          ),
                          _StatusFilter.owned: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            child: Text('Sahip', style: TextStyle(fontSize: 13)),
                          ),
                          _StatusFilter.wishlist: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            child: Text('İstek', style: TextStyle(fontSize: 13)),
                          ),
                          _StatusFilter.favorite: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            child: Text('Favori', style: TextStyle(fontSize: 13)),
                          ),
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: widget.category.icon,
                    title: 'Henüz ürün yok',
                    message: '"${widget.category.label}" kategorisinde bu filtreye uyan ürün bulunamadı.',
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: ListToolbar(
                    itemCount: filtered.length,
                    viewMode: widget.settings.viewMode,
                    sort: widget.settings.sort,
                  ),
                ),
                ValueListenableBuilder<ItemSort>(
                  valueListenable: widget.settings.sort,
                  builder: (context, sort, _) {
                    final sorted = filtered.sortedBy(sort);
                    return ValueListenableBuilder<ItemViewMode>(
                      valueListenable: widget.settings.viewMode,
                      builder: (context, viewMode, _) {
                        if (viewMode == ItemViewMode.list) {
                          return SliverPadding(
                            padding: const EdgeInsets.only(bottom: 32),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final item = sorted[index];
                                  return SwipeActions(
                                    item: item,
                                    repository: widget.repository,
                                    child: ItemRow(item: item, onTap: () => _openDetail(item)),
                                  );
                                },
                                childCount: sorted.length,
                              ),
                            ),
                          );
                        }
                        return SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                          sliver: SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              childAspectRatio: 0.72,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final item = sorted[index];
                                return ItemCard(item: item, onTap: () => _openDetail(item));
                              },
                              childCount: sorted.length,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
