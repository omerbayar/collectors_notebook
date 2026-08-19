import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_settings.dart';
import '../data/collection_repository.dart';
import '../theme/app_colors.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'item_list_screen.dart';

/// Alt gezinme çubuğunu ve ana sekmeleri barındıran kök iskelet.
class RootShell extends StatefulWidget {
  final CollectionRepository repository;
  final AppSettings settings;

  const RootShell({super.key, required this.repository, required this.settings});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;
  late final List<Widget> _pages = [
    HomeScreen(repository: widget.repository, settings: widget.settings),
    CategoriesScreen(repository: widget.repository, settings: widget.settings),
    ItemListScreen(
      repository: widget.repository,
      settings: widget.settings,
      title: 'Favoriler',
      emptyIcon: CupertinoIcons.heart,
      emptyTitle: 'Favori ürün yok',
      emptyMessage: 'Beğendiğin parçaları favorilere ekleyerek burada hızlıca bulabilirsin.',
      itemsProvider: (r) => r.favorites,
      prefillFavorite: true,
    ),
    ItemListScreen(
      repository: widget.repository,
      settings: widget.settings,
      title: 'İstek Listesi',
      emptyIcon: CupertinoIcons.bookmark,
      emptyTitle: 'İstek listesi boş',
      emptyMessage: 'Almayı planladığın parçaları istek listesine ekleyerek takip et.',
      itemsProvider: (r) => r.wishlist,
      prefillWishlist: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.separator, width: 0.5)),
        ),
        child: CupertinoTabBar(
          currentIndex: _index,
          backgroundColor: colors.canvas.withValues(alpha: 0.92),
          activeColor: colors.accent,
          inactiveColor: colors.inkSecondary,
          onTap: (value) {
            if (value != _index) HapticFeedback.selectionClick();
            setState(() => _index = value);
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.house),
              activeIcon: Icon(CupertinoIcons.house_fill),
              label: 'Ana Sayfa',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.square_grid_2x2),
              activeIcon: Icon(CupertinoIcons.square_grid_2x2_fill),
              label: 'Kategoriler',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.heart),
              activeIcon: Icon(CupertinoIcons.heart_fill),
              label: 'Favoriler',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.bookmark),
              activeIcon: Icon(CupertinoIcons.bookmark_fill),
              label: 'İstek Listesi',
            ),
          ],
        ),
      ),
    );
  }
}
