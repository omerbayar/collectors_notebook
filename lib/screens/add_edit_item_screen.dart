import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../data/collection_repository.dart';
import '../data/image_storage.dart';
import '../models/category.dart';
import '../models/collection_item.dart';
import '../models/item_condition.dart';

/// Yeni ürün ekleme veya mevcut bir ürünü düzenleme formu.
///
/// [editingItem] verilirse form o ürünün alanlarıyla doldurulur ve
/// kaydedildiğinde güncelleme yapılır; verilmezse yeni bir kayıt oluşturulur.
class AddEditItemScreen extends StatefulWidget {
  final CollectionRepository repository;
  final CollectionItem? editingItem;
  final String? initialCategoryId;

  const AddEditItemScreen({
    super.key,
    required this.repository,
    this.editingItem,
    this.initialCategoryId,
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
  final _customCategoryController = TextEditingController();

  late String _categoryId;
  bool _customCategorySelected = false;
  String? _imagePath;
  int _quantity = 1;
  DateTime? _acquiredDate;
  ItemCondition _condition = ItemCondition.good;
  bool _isFavorite = false;
  bool _isWishlist = false;
  bool _saving = false;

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
      _customCategorySelected = !CollectionCategory.builtIn.any((c) => c.id == item.categoryId);
      if (_customCategorySelected) _customCategoryController.text = item.categoryId;
      _imagePath = item.imagePath;
      _quantity = item.quantity;
      _acquiredDate = item.acquiredDate;
      _condition = item.condition;
      _isFavorite = item.isFavorite;
      _isWishlist = item.isWishlist;
    } else {
      _categoryId = widget.initialCategoryId ?? CollectionCategory.books.id;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _valueController.dispose();
    _notesController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final path = await ImageStorage.pickAndStore(source: source);
    if (path != null) setState(() => _imagePath = path);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _acquiredDate ?? now,
      firstDate: DateTime(1950),
      lastDate: now,
    );
    if (picked != null) setState(() => _acquiredDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final categoryId = _customCategorySelected
        ? _customCategoryController.text.trim()
        : _categoryId;

    final item = CollectionItem(
      id: widget.editingItem?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      categoryId: categoryId.isEmpty ? CollectionCategory.other.id : categoryId,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('d MMMM yyyy', 'tr_TR');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ürünü Düzenle' : 'Yeni Ürün Ekle'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Center(child: _buildImagePicker(theme)),
            const SizedBox(height: 28),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Ürün adı'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Ürün adı gerekli' : null,
            ),
            const SizedBox(height: 18),
            Text('Kategori', style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ...CollectionCategory.builtIn.map((c) {
                  final selected = !_customCategorySelected && _categoryId == c.id;
                  return ChoiceChip(
                    label: Text(c.label),
                    avatar: Icon(c.icon, size: 18),
                    selected: selected,
                    onSelected: (_) => setState(() {
                      _customCategorySelected = false;
                      _categoryId = c.id;
                    }),
                  );
                }),
                ChoiceChip(
                  label: const Text('Özel kategori'),
                  avatar: const Icon(Icons.edit_rounded, size: 18),
                  selected: _customCategorySelected,
                  onSelected: (_) => setState(() => _customCategorySelected = true),
                ),
              ],
            ),
            if (_customCategorySelected) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _customCategoryController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Kategori adı (örn. Plaklar)'),
                validator: (v) {
                  if (!_customCategorySelected) return null;
                  return (v == null || v.trim().isEmpty) ? 'Kategori adı gerekli' : null;
                },
              ),
            ],
            const SizedBox(height: 18),
            TextFormField(
              controller: _brandController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Marka / Yazar / Üretici (opsiyonel)'),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _valueController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Değer (₺, opsiyonel)'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: _buildQuantityStepper(theme)),
              ],
            ),
            const SizedBox(height: 18),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(18),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Edinme tarihi (opsiyonel)'),
                child: Row(
                  children: [
                    Icon(Icons.event_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 10),
                    Text(
                      _acquiredDate != null ? dateFormat.format(_acquiredDate!) : 'Tarih seç',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('Durum', style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ItemCondition.values.map((c) {
                return ChoiceChip(
                  label: Text(c.label),
                  selected: _condition == c,
                  onSelected: (_) => setState(() => _condition = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Notlar (opsiyonel)'),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Favorilere ekle'),
              secondary: const Icon(Icons.favorite_rounded),
              value: _isFavorite,
              onChanged: (v) => setState(() => _isFavorite = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('İstek listesinde (henüz alınmadı)'),
              secondary: const Icon(Icons.bookmark_rounded),
              value: _isWishlist,
              onChanged: (v) => setState(() => _isWishlist = v),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(_isEditing ? 'Değişiklikleri Kaydet' : 'Koleksiyona Ekle'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker(ThemeData theme) {
    return GestureDetector(
      onTap: () => _showImageSourceSheet(context),
      child: Container(
        width: 132,
        height: 132,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(28),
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
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_rounded, color: theme.colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    'Fotoğraf ekle',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildQuantityStepper(ThemeData theme) {
    return InputDecorator(
      decoration: const InputDecoration(labelText: 'Adet'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          Text('$_quantity', style: theme.textTheme.titleMedium),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() => _quantity++),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
    );
  }

  void _showImageSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: const Text('Galeriden seç'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_rounded),
                title: const Text('Fotoğraf çek'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              if (_imagePath != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded),
                  title: const Text('Fotoğrafı kaldır'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    setState(() => _imagePath = null);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
