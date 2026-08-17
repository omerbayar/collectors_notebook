import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/collection_repository.dart';
import '../models/collection_item.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_card.dart';
import '../widgets/search_field.dart';
import 'item_detail_screen.dart';

/// Favoriler ve İstek Listesi sekmelerinde kullanılan genel amaçlı, arama
/// destekli ürün grid ekranı.
class ItemListScreen extends StatefulWidget {
  final CollectionRepository repository;
  final String title;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final List<CollectionItem> Function(CollectionRepository repository) itemsProvider;

  const ItemListScreen({
    super.key,
    required this.repository,
    required this.title,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.itemsProvider,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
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
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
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
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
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
}
