import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../data/app_settings.dart';
import '../data/collection_repository.dart';
import '../models/category.dart';
import '../models/collection_item.dart';
import '../theme/app_colors.dart';
import '../widgets/category_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/ios_nav_bar.dart';
import '../widgets/inset_group.dart';
import '../widgets/item_card.dart';
import '../widgets/search_field.dart';
import '../widgets/section_header.dart';
import 'add_edit_item_screen.dart';
import 'categories_screen.dart';
import 'category_detail_screen.dart';
import 'item_detail_screen.dart';

/// Uygulamanın ana ekranı: kişisel karşılama, özet istatistikler, kategori
/// kısayolları ve son eklenen ürünlerden oluşan sakin bir kontrol paneli.
class HomeScreen extends StatefulWidget {
  final CollectionRepository repository;
  final AppSettings settings;

  const HomeScreen({super.key, required this.repository, required this.settings});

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

  void _openDetail(CollectionItem item) {
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => ItemDetailScreen(repository: widget.repository, itemId: item.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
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
              IosLargeTitleBar(
                title: 'Koleksiyonum',
                trailing: IosNavAddButton(
                  onPressed: () => Navigator.of(context).push(
                    CupertinoPageRoute(
                      fullscreenDialog: true,
                      builder: (_) => AddEditItemScreen(repository: widget.repository),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    '$_greeting · ${dateFormat.format(DateTime.now())}',
                    style: theme.textTheme.bodyMedium?.copyWith(color: colors.inkSecondary),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
                      icon: CupertinoIcons.square_stack_3d_up,
                      title: 'Koleksiyonun henüz boş',
                      message: 'İlk kitabını, Lego setini ya da Hot Wheels arabanı ekleyerek defterini oluşturmaya başla.',
                      action: FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          CupertinoPageRoute(
                            fullscreenDialog: true,
                            builder: (_) => AddEditItemScreen(repository: widget.repository),
                          ),
                        ),
                        icon: const Icon(CupertinoIcons.add),
                        label: const Text('İlk ürünü ekle'),
                      ),
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(child: _buildStats(stats)),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: SectionHeader(
                        title: 'Kategoriler',
                        actionLabel: 'Tümü',
                        onAction: () => Navigator.of(context).push(
                          CupertinoPageRoute(
                            builder: (_) => CategoriesScreen(
                              repository: widget.repository,
                              settings: widget.settings,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 1.15,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final category = CollectionCategory.builtIn[index];
                          final count = allItems.where((i) => i.categoryId == category.id).length;
                          return CategoryCard(
                            category: category,
                            itemCount: count,
                            onTap: () => Navigator.of(context).push(
                              CupertinoPageRoute(
                                builder: (_) => CategoryDetailScreen(
                                  repository: widget.repository,
                                  settings: widget.settings,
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
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: SectionHeader(title: 'Son eklenenler'),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 236,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        scrollDirection: Axis.horizontal,
                        itemCount: recentItems.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final item = recentItems[index];
                          return SizedBox(
                            width: 150,
                            child: ItemCard(item: item, onTap: () => _openDetail(item)),
                          );
                        },
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
                  ),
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
    return InsetSection(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCell(
                icon: CupertinoIcons.cube_box,
                label: 'Toplam ürün',
                value: '${stats.totalItems}',
              ),
            ),
            _statDivider(context),
            Expanded(
              child: _StatCell(
                icon: CupertinoIcons.square_grid_2x2,
                label: 'Kategori',
                value: '${stats.totalCategories}',
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _StatCell(
                icon: CupertinoIcons.money_dollar,
                label: 'Koleksiyon değeri',
                value: currency.format(stats.totalValue),
              ),
            ),
            _statDivider(context),
            Expanded(
              child: _StatCell(
                icon: CupertinoIcons.heart,
                label: 'Favoriler',
                value: '${stats.favoriteCount}',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statDivider(BuildContext context) {
    return Container(width: 0.5, color: context.appColors.separator);
  }

  Widget _buildSearchResults(List<CollectionItem> results) {
    if (results.isEmpty) {
      return SliverToBoxAdapter(
        child: EmptyState(
          icon: CupertinoIcons.search,
          title: 'Sonuç bulunamadı',
          message: '"$_query" ile eşleşen bir ürün yok.',
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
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
            return ItemCard(item: item, onTap: () => _openDetail(item));
          },
          childCount: results.length,
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCell({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.accent, size: 20),
          const SizedBox(height: 10),
          Text(value, style: theme.textTheme.headlineMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: colors.inkSecondary)),
        ],
      ),
    );
  }
}
