import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../data/collection_repository.dart';
import '../data/image_storage.dart';
import '../models/category.dart';
import '../models/collection_item.dart';
import '../models/item_condition.dart';
import '../theme/app_colors.dart';
import '../widgets/ios_nav_bar.dart';
import '../widgets/ios_sheets.dart';
import '../widgets/inset_group.dart';
import 'category_picker_screen.dart';

/// Yeni ürün ekleme veya mevcut bir ürünü düzenleme formu.
///
/// [editingItem] verilirse form o ürünün alanlarıyla doldurulur ve
/// kaydedildiğinde güncelleme yapılır; verilmezse yeni bir kayıt oluşturulur.
/// [initialFavorite]/[initialWishlist] Favoriler/İstek Listesi sekmelerinden
/// eklenen yeni ürünleri ilgili bayrakla ön-doldurmak için kullanılır.
class AddEditItemScreen extends StatefulWidget {
  final CollectionRepository repository;
  final CollectionItem? editingItem;
  final String? initialCategoryId;
  final bool initialFavorite;
  final bool initialWishlist;

  const AddEditItemScreen({
    super.key,
    required this.repository,
    this.editingItem,
    this.initialCategoryId,
    this.initialFavorite = false,
    this.initialWishlist = false,
  });

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _valueController = TextEditingController();
  final _notesController = TextEditingController();

  late String _categoryId;
  String? _imagePath;
  int _quantity = 1;
  DateTime? _acquiredDate;
  ItemCondition _condition = ItemCondition.good;
  bool _isFavorite = false;
  bool _isWishlist = false;
  bool _saving = false;
  bool _dirty = false;

  bool get _isEditing => widget.editingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.editingItem;
    if (item != null) {
      _nameController.text = item.name;
      _brandController.text = item.brand ?? '';
      _valueController.text = item.value != null ? item.value!.toStringAsFixed(0) : '';
      _notesController.text = item.notes ?? '';
      _categoryId = item.categoryId;
      _imagePath = item.imagePath;
      _quantity = item.quantity;
      _acquiredDate = item.acquiredDate;
      _condition = item.condition;
      _isFavorite = item.isFavorite;
      _isWishlist = item.isWishlist;
    } else {
      _categoryId = widget.initialCategoryId ?? CollectionCategory.books.id;
      _isFavorite = widget.initialFavorite;
      _isWishlist = widget.initialWishlist;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _valueController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickImage(ImageSource source) async {
    final path = await ImageStorage.pickAndStore(source: source);
    if (path != null) {
      setState(() {
        _imagePath = path;
        _dirty = true;
      });
    }
  }

  Future<void> _pickCategory() async {
    final result = await Navigator.of(context).push<String>(
      CupertinoPageRoute(
        builder: (_) => CategoryPickerScreen(
          repository: widget.repository,
          selectedCategoryId: _categoryId,
        ),
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        _categoryId = result;
        _dirty = true;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showIosDatePicker(
      context,
      initialDate: _acquiredDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _acquiredDate = picked;
        _dirty = true;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.mediumImpact();
    setState(() => _saving = true);

    final item = CollectionItem(
      id: widget.editingItem?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      categoryId: _categoryId,
      imagePath: _imagePath,
      brand: _brandController.text.trim().isEmpty ? null : _brandController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      quantity: _quantity,
      value: double.tryParse(_valueController.text.replaceAll(',', '.')),
      acquiredDate: _acquiredDate,
      condition: _condition,
      isFavorite: _isFavorite,
      isWishlist: _isWishlist,
      createdAt: widget.editingItem?.createdAt ?? DateTime.now(),
    );

    if (_isEditing) {
      await widget.repository.updateItem(item);
    } else {
      await widget.repository.addItem(item);
    }

    if (mounted) Navigator.of(context).pop(item);
  }

  Future<void> _handleCancel() async {
    if (!_dirty) {
      Navigator.of(context).pop();
      return;
    }
    final index = await showIosActionSheet(
      context,
      title: 'Değişiklikleri sil?',
      message: 'Kaydetmeden çıkarsan yaptığın değişiklikler kaybolur.',
      actions: const [('Değişiklikleri sil', true)],
      cancelLabel: 'Düzenlemeye devam et',
    );
    if (index != null && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final dateFormat = DateFormat('d MMMM yyyy', 'tr_TR');
    final category = CollectionCategory.byId(_categoryId);

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleCancel();
      },
      child: Scaffold(
        backgroundColor: colors.groupedCanvas,
        appBar: iosModalNavBar(
          context,
          title: _isEditing ? 'Ürünü Düzenle' : 'Yeni Ürün',
          leading: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _handleCancel,
            child: const Text('İptal'),
          ),
          trailing: _saving
              ? const CupertinoActivityIndicator()
              : CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _save,
                  child: const Text('Kaydet', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
        ),
        body: Form(
          key: _formKey,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 32),
            children: [
              Center(child: _buildImagePicker(colors, category)),
              const SizedBox(height: 24),
              InsetSection(
                title: 'Temel',
                children: [
                  InsetFieldRow(
                    child: TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Ürün adı',
                        border: InputBorder.none,
                        filled: false,
                        isDense: true,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Ürün adı gerekli' : null,
                    ),
                  ),
                  InsetFieldRow(
                    child: TextFormField(
                      controller: _brandController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Marka / Yazar (opsiyonel)',
                        border: InputBorder.none,
                        filled: false,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              InsetSection(
                title: 'Sınıflandırma',
                children: [
                  InsetRow(
                    label: 'Kategori',
                    value: category.label,
                    showChevron: true,
                    onTap: _pickCategory,
                  ),
                  InsetFieldRow(
                    child: Row(
                      children: [
                        Text('Durum', style: theme.textTheme.bodyLarge),
                        const Spacer(),
                        SizedBox(
                          width: 220,
                          child: CupertinoSlidingSegmentedControl<ItemCondition>(
                            groupValue: _condition,
                            padding: const EdgeInsets.all(2),
                            children: {
                              for (final c in ItemCondition.values)
                                c: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Text(c.shortLabel, style: const TextStyle(fontSize: 13)),
                                ),
                            },
                            onValueChanged: (value) {
                              if (value == null) return;
                              HapticFeedback.selectionClick();
                              setState(() {
                                _condition = value;
                                _dirty = true;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              InsetSection(
                title: 'Detay',
                children: [
                  InsetFieldRow(
                    child: Row(
                      children: [
                        Text('Adet', style: theme.textTheme.bodyLarge),
                        const Spacer(),
                        _buildQuantityStepper(colors),
                      ],
                    ),
                  ),
                  InsetFieldRow(
                    child: TextFormField(
                      controller: _valueController,
                      textAlign: TextAlign.end,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: theme.textTheme.bodyLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                      decoration: const InputDecoration(
                        labelText: 'Değer (₺)',
                        border: InputBorder.none,
                        filled: false,
                        isDense: true,
                      ),
                    ),
                  ),
                  InsetRow(
                    label: 'Edinme tarihi',
                    value: _acquiredDate != null ? dateFormat.format(_acquiredDate!) : 'Seç',
                    showChevron: true,
                    onTap: _pickDate,
                  ),
                ],
              ),
              InsetSection(
                title: 'Notlar',
                children: [
                  InsetFieldRow(
                    child: TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      minLines: 1,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Notlar (opsiyonel)',
                        border: InputBorder.none,
                        filled: false,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              InsetSection(
                children: [
                  InsetRow(
                    label: 'Favorilere ekle',
                    leadingIcon: Icon(CupertinoIcons.heart, color: colors.accent, size: 20),
                    trailing: Switch.adaptive(
                      value: _isFavorite,
                      onChanged: (v) => setState(() {
                        _isFavorite = v;
                        _dirty = true;
                      }),
                    ),
                  ),
                  InsetRow(
                    label: 'İstek listesinde',
                    leadingIcon: Icon(CupertinoIcons.bookmark, color: colors.accent, size: 20),
                    trailing: Switch.adaptive(
                      value: _isWishlist,
                      onChanged: (v) => setState(() {
                        _isWishlist = v;
                        _dirty = true;
                      }),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker(AppColors colors, CollectionCategory category) {
    return GestureDetector(
      onTap: () => _showImageSourceSheet(context),
      child: Container(
        width: 132,
        height: 132,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.separator, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: _imagePath != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(File(_imagePath!), fit: BoxFit.cover),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(CupertinoIcons.pencil, color: Colors.white, size: 14),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(CupertinoIcons.camera, color: colors.accent, size: 26),
                  const SizedBox(height: 8),
                  Text(
                    'Fotoğraf ekle',
                    style: TextStyle(color: colors.inkSecondary, fontSize: 12),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildQuantityStepper(AppColors colors) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(32, 32),
          onPressed: _quantity > 1
              ? () => setState(() {
                    _quantity--;
                    _dirty = true;
                  })
              : null,
          child: Icon(CupertinoIcons.minus_circle, color: colors.accent, size: 24),
        ),
        SizedBox(
          width: 32,
          child: Text('$_quantity', textAlign: TextAlign.center),
        ),
        CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(32, 32),
          onPressed: () => setState(() {
            _quantity++;
            _dirty = true;
          }),
          child: Icon(CupertinoIcons.plus_circle, color: colors.accent, size: 24),
        ),
      ],
    );
  }

  void _showImageSourceSheet(BuildContext context) async {
    final actions = <(String, bool)>[
      ('Galeriden seç', false),
      ('Fotoğraf çek', false),
      if (_imagePath != null) ('Fotoğrafı kaldır', true),
    ];
    final index = await showIosActionSheet(context, actions: actions);
    if (index == null) return;
    if (index == 0) {
      _pickImage(ImageSource.gallery);
    } else if (index == 1) {
      _pickImage(ImageSource.camera);
    } else {
      setState(() {
        _imagePath = null;
        _dirty = true;
      });
    }
  }
}
