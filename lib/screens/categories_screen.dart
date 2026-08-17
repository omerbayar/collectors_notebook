import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/collection_repository.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import 'category_detail_screen.dart';

/// Tüm sabit kategorilerin ve kullanıcının eklediği özel kategorilerin
/// grid halinde listelendiği ekran.
class CategoriesScreen extends StatelessWidget {
  final CollectionRepository repository;

  const CategoriesScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kategoriler')),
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

          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.05,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final count = items.where((i) => i.categoryId == category.id).length;
              return CategoryCard(
                category: category,
                itemCount: count,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CategoryDetailScreen(
                        repository: repository,
                        category: category,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
