import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/collection_repository.dart';
import '../models/collection_item.dart';
import '../theme/app_colors.dart';
import 'ios_sheets.dart';

/// Bir liste öğesini (satır ya da kart) kaydırma aksiyonlarıyla sarmalar:
/// sola kaydırma → onaylı sil + geri al bildirimi, sağa kaydırma → favori
/// aç/kapa (satır yerinde kalır — iOS kalıbı).
class SwipeActions extends StatelessWidget {
  final CollectionItem item;
  final CollectionRepository repository;
  final Widget child;

  const SwipeActions({
    super.key,
    required this.item,
    required this.repository,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Dismissible(
      key: ValueKey(item.id),
      background: _SwipeBackground(
        alignment: Alignment.centerLeft,
        color: colors.accent,
        icon: item.isFavorite ? CupertinoIcons.heart_slash_fill : CupertinoIcons.heart_fill,
        label: item.isFavorite ? 'Favoriden çıkar' : 'Favori',
      ),
      secondaryBackground: _SwipeBackground(
        alignment: Alignment.centerRight,
        color: colors.destructive,
        icon: CupertinoIcons.trash_fill,
        label: 'Sil',
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          HapticFeedback.lightImpact();
          repository.toggleFavorite(item);
          return false;
        }
        final confirmed = await showIosDeleteConfirm(
          context,
          title: '"${item.name}" silinsin mi?',
          message: 'Bu işlem geri alınabilir.',
        );
        if (confirmed == true) {
          HapticFeedback.heavyImpact();
          return true;
        }
        return false;
      },
      onDismissed: (direction) {
        repository.deleteItem(item.id);
        showUndoSnack(
          context,
          message: '"${item.name}" silindi',
          onUndo: () => repository.addItem(item),
        );
      },
      child: child,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  final Alignment alignment;
  final Color color;
  final IconData icon;
  final String label;

  const _SwipeBackground({
    required this.alignment,
    required this.color,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
