import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/app_settings.dart';
import '../data/collection_repository.dart';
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

/// Favoriler ve İstek Listesi sekmelerinde kullanılan genel amaçlı, arama
/// destekli ürün listesi ekranı (ızgara/liste geçişli).
class ItemListScreen extends StatefulWidget {
  final CollectionRepository repository;
  final AppSettings settings;
  final String title;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final List<CollectionItem> Function(CollectionRepository repository) itemsProvider;
  final bool prefillFavorite;
  final bool prefillWishlist;

  const ItemListScreen({
    super.key,
    required this.repository,
    required this.settings,
    required this.title,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.itemsProvider,
    this.prefillFavorite = false,
    this.prefillWishlist = false,
  });

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAdd() {
    Navigator.of(context).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (_) => AddEditItemScreen(
          repository: widget.repository,
          initialFavorite: widget.prefillFavorite,
          initialWishlist: widget.prefillWishlist,
        ),
      ),
    );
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
          var items = widget.itemsProvider(widget.repository);
          if (_query.isNotEmpty) {
            final q = _query.toLowerCase();
            items = items.where((i) => i.name.toLowerCase().contains(q)).toList();
          }

          return CustomScrollView(
            slivers: [
              IosLargeTitleBar(
                title: widget.title,
                trailing: IosNavAddButton(onPressed: _openAdd),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: SearchField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
              ),
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: widget.emptyIcon,
                    title: widget.emptyTitle,
                    message: widget.emptyMessage,
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: ListToolbar(
                    itemCount: items.length,
                    viewMode: widget.settings.viewMode,
                    sort: widget.settings.sort,
                  ),
                ),
                ValueListenableBuilder<ItemSort>(
                  valueListenable: widget.settings.sort,
                  builder: (context, sort, _) {
                    final sorted = items.sortedBy(sort);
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
