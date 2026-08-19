import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/list_options.dart';
import '../theme/app_colors.dart';
import 'ios_sheets.dart';

/// Arama alanının altında yer alan tek satırlık araç çubuğu: solda sonuç
/// sayısı, sağda ızgara/liste geçişi ve sıralama eylem sayfası tetikleyicisi.
class ListToolbar extends StatelessWidget {
  final int itemCount;
  final ValueNotifier<ItemViewMode> viewMode;
  final ValueNotifier<ItemSort> sort;

  const ListToolbar({
    super.key,
    required this.itemCount,
    required this.viewMode,
    required this.sort,
  });

  Future<void> _pickSort(BuildContext context) async {
    final options = ItemSort.values;
    final index = await showIosActionSheet(
      context,
      title: 'Sırala',
      actions: [for (final o in options) (o == sort.value ? '${o.label} ✓' : o.label, false)],
    );
    if (index != null) {
      HapticFeedback.selectionClick();
      sort.value = options[index];
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$itemCount ürün',
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.inkSecondary),
            ),
          ),
          ValueListenableBuilder<ItemSort>(
            valueListenable: sort,
            builder: (context, value, _) => CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
              onPressed: () => _pickSort(context),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.arrow_up_arrow_down, size: 16, color: colors.accent),
                  const SizedBox(width: 4),
                  Text(value.label, style: theme.textTheme.bodyMedium?.copyWith(color: colors.accent)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          ValueListenableBuilder<ItemViewMode>(
            valueListenable: viewMode,
            builder: (context, value, _) => CupertinoSlidingSegmentedControl<ItemViewMode>(
              groupValue: value,
              backgroundColor: colors.groupedCanvas,
              thumbColor: colors.surface,
              padding: const EdgeInsets.all(2),
              children: const {
                ItemViewMode.grid: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Icon(CupertinoIcons.square_grid_2x2, size: 17),
                ),
                ItemViewMode.list: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Icon(CupertinoIcons.list_bullet, size: 17),
                ),
              },
              onValueChanged: (mode) {
                if (mode == null) return;
                HapticFeedback.selectionClick();
                viewMode.value = mode;
              },
            ),
          ),
        ],
      ),
    );
  }
}
