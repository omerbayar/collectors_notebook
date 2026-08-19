import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/collection_repository.dart';
import '../models/category.dart';
import '../theme/app_colors.dart';
import '../widgets/ios_nav_bar.dart';
import '../widgets/inset_group.dart';

/// iOS tarzı tikli kategori seçim ekranı. Dahili kategorilerin yanı sıra
/// daha önce kullanılmış özel kategorileri de listeler ve yeni bir özel
/// kategori tanımlamaya izin verir. Seçilen kategori id'sini `pop` ile döner.
class CategoryPickerScreen extends StatefulWidget {
  final CollectionRepository repository;
  final String? selectedCategoryId;

  const CategoryPickerScreen({super.key, required this.repository, this.selectedCategoryId});

  @override
  State<CategoryPickerScreen> createState() => _CategoryPickerScreenState();
}

class _CategoryPickerScreenState extends State<CategoryPickerScreen> {
  final _customController = TextEditingController();
  bool _addingCustom = false;

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final customIds = widget.repository.allItems
        .map((i) => i.categoryId)
        .where((id) => !CollectionCategory.builtIn.any((c) => c.id == id))
        .toSet();
    final categories = [
      ...CollectionCategory.builtIn,
      ...customIds.map(CollectionCategory.byId),
    ];

    return Scaffold(
      backgroundColor: colors.groupedCanvas,
      appBar: iosModalNavBar(
        context,
        title: 'Kategori',
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        trailing: const SizedBox.shrink(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 20, 0, 32),
        children: [
          InsetSection(
            children: [
              for (final category in categories)
                InsetRow(
                  label: category.label,
                  leadingIcon: Icon(category.icon, color: category.toneFor(Theme.of(context).brightness), size: 20),
                  trailing: widget.selectedCategoryId == category.id
                      ? Icon(CupertinoIcons.check_mark, color: colors.accent, size: 20)
                      : null,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.of(context).pop(category.id);
                  },
                ),
            ],
          ),
          InsetSection(
            children: [
              if (!_addingCustom)
                InsetRow(
                  label: 'Özel kategori ekle',
                  leadingIcon: Icon(CupertinoIcons.add_circled, color: colors.accent, size: 20),
                  onTap: () => setState(() => _addingCustom = true),
                )
              else
                InsetFieldRow(
                  child: CupertinoTextField(
                    controller: _customController,
                    placeholder: 'Kategori adı (örn. Plaklar)',
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: const BoxDecoration(),
                    padding: EdgeInsets.zero,
                    onSubmitted: (value) {
                      final trimmed = value.trim();
                      if (trimmed.isNotEmpty) Navigator.of(context).pop(trimmed);
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
