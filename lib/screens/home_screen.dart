import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../data/collection_repository.dart';
import '../models/category.dart';
import '../models/collection_item.dart';
import '../widgets/category_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/item_card.dart';
import '../widgets/search_field.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import 'add_edit_item_screen.dart';
import 'categories_screen.dart';
import 'category_detail_screen.dart';
import 'item_detail_screen.dart';

/// Uygulamanın ana ekranı: kişisel karşılama, özet istatistikler, kategori
/// kısayolları ve son eklenen ürünlerden oluşan modern bir kontrol paneli.
class HomeScreen extends StatefulWidget {
  final CollectionRepository repository;

  const HomeScreen({super.key, required this.repository});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 6) return 'İyi geceler';
    if (hour < 12) return 'Günaydın';
    if (hour < 18) return 'İyi günler';
    return 'İyi akşamlar';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('d MMMM EEEE', 'tr_TR');

    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: widget.repository.box.listenable(),
        builder: (context, Box<Map> box, _) {
          final stats = widget.repository.stats;
          final allItems = widget.repository.allItems;
          final recentItems = allItems.take(10).toList();
          final searchResults = _query.isEmpty ? <CollectionItem>[] : widget.repository.search(_query);

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting,
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateFormat.format(DateTime.now()),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: SearchField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
              ),
              if (_query.isNotEmpty)
                _buildSearchResults(searchResults)
              else ...[
                if (allItems.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.collections_bookmark_rounded,
                      title: 'Koleksiyonun henüz boş',
                      message: 'İlk kitabını, Lego setini ya da Hot Wheels arabanı ekleyerek defterini oluşturmaya başla.',
                      action: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AddEditItemScreen(repository: widget.repository),
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('İlk ürünü ekle'),
                      ),
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(child: _buildStats(stats)),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: SectionHeader(
                        title: 'Kategoriler',
                        actionLabel: 'Tümü',
                        onAction: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CategoriesScreen(repository: widget.repository),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 1.35,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final category = CollectionCategory.builtIn[index];
                          final count = allItems.where((i) => i.categoryId == category.id).length;
                          return CategoryCard(
                            category: category,
                            itemCount: count,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CategoryDetailScreen(
                                  repository: widget.repository,
                                  category: category,
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: CollectionCategory.builtIn.length,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: SectionHeader(title: 'Son eklenenler'),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 236,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                        scrollDirection: Axis.horizontal,
                        itemCount: recentItems.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final item = recentItems[index];
                          return SizedBox(
                            width: 150,
                            child: ItemCard(
                              item: item,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ItemDetailScreen(
                                    repository: widget.repository,
                                    itemId: item.id,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 110)),
                ],
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildStats(CollectionStats stats) {
    final currency = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);
    return SizedBox(
      height: 148,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        scrollDirection: Axis.horizontal,
        children: [
          StatCard(
            label: 'Toplam ürün',
            value: '${stats.totalItems}',
            icon: Icons.inventory_2_rounded,
            color: Colors.indigo,
          ),
          const SizedBox(width: 12),
          StatCard(
            label: 'Kategori',
            value: '${stats.totalCategories}',
            icon: Icons.category_rounded,
            color: Colors.teal,
          ),
          const SizedBox(width: 12),
          StatCard(
            label: 'Koleksiyon değeri',
            value: currency.format(stats.totalValue),
            icon: Icons.payments_rounded,
            color: Colors.orange,
          ),
          const SizedBox(width: 12),
          StatCard(
            label: 'Favoriler',
            value: '${stats.favoriteCount}',
            icon: Icons.favorite_rounded,
            color: Colors.redAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(List<CollectionItem> results) {
    if (results.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Sonuç bulunamadı',
          message: '"$_query" ile eşleşen bir ürün yok.',
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.72,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = results[index];
            return ItemCard(
              item: item,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ItemDetailScreen(repository: widget.repository, itemId: item.id),
                ),
              ),
            );
          },
          childCount: results.length,
        ),
      ),
    );
  }
}
