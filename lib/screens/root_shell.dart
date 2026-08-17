import 'package:flutter/material.dart';

import '../data/collection_repository.dart';
import 'add_edit_item_screen.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'item_list_screen.dart';

/// Alt gezinme çubuğunu ve ana sekmeleri barındıran kök iskelet.
class RootShell extends StatefulWidget {
  final CollectionRepository repository;

  const RootShell({super.key, required this.repository});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(repository: widget.repository),
      CategoriesScreen(repository: widget.repository),
      ItemListScreen(
        repository: widget.repository,
        title: 'Favoriler',
        emptyIcon: Icons.favorite_border_rounded,
        emptyTitle: 'Favori ürün yok',
        emptyMessage: 'Beğendiğin parçaları favorilere ekleyerek burada hızlıca bulabilirsin.',
        itemsProvider: (r) => r.favorites,
      ),
      ItemListScreen(
        repository: widget.repository,
        title: 'İstek Listesi',
        emptyIcon: Icons.bookmark_border_rounded,
        emptyTitle: 'İstek listesi boş',
        emptyMessage: 'Almayı planladığın parçaları istek listesine ekleyerek takip et.',
        itemsProvider: (r) => r.wishlist,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddEditItemScreen(repository: widget.repository),
            ),
          );
        },
        child: const Icon(Icons.add_rounded),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Kategoriler',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favoriler',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'İstek Listesi',
          ),
        ],
      ),
    );
  }
}
