import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/app_settings.dart';
import '../data/collection_repository.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import '../widgets/ios_nav_bar.dart';
import 'add_edit_item_screen.dart';
import 'category_detail_screen.dart';

/// Tüm sabit kategorilerin ve kullanıcının eklediği özel kategorilerin
/// grid halinde listelendiği ekran.
class CategoriesScreen extends StatelessWidget {
  final CollectionRepository repository;
  final AppSettings settings;

  const CategoriesScreen({super.key, required this.repository, required this.settings});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: repository.box.listenable(),
        builder: (context, Box<Map> box, _) {
          final items = repository.allItems;
          final customIds = items
              .map((i) => i.categoryId)
              .where((id) => !CollectionCategory.builtIn.any((c) => c.id == id))
              .toSet();
          final categories = [
            ...CollectionCategory.builtIn,
            ...customIds.map(CollectionCategory.byId),
          ];

          return CustomScrollView(
            slivers: [
              IosLargeTitleBar(
                title: 'Kategoriler',
                trailing: IosNavAddButton(
                  onPressed: () => Navigator.of(context).push(
                    CupertinoPageRoute(
                      fullscreenDialog: true,
                      builder: (_) => AddEditItemScreen(repository: repository),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.0,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final category = categories[index];
                      final count = items.where((i) => i.categoryId == category.id).length;
                      return CategoryCard(
                        category: category,
                        itemCount: count,
                        onTap: () {
                          Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (_) => CategoryDetailScreen(
                                repository: repository,
                                settings: settings,
                                category: category,
                              ),
                            ),
                          );
                        },
                      );
                    },
                    childCount: categories.length,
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
