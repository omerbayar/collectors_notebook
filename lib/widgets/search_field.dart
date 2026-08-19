import 'package:flutter/cupertino.dart';

/// Uygulama genelinde kullanılan arama çubuğu — iOS'un yerel arama alanı
/// görünümünde (`CupertinoSearchTextField`). Dış API (`controller`,
/// `hintText`, `onChanged`) sabit kalır; çağıran ekranlar değişmez.
class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;

  const SearchField({
    super.key,
    required this.controller,
    this.hintText = 'Koleksiyonda ara...',
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoSearchTextField(
      controller: controller,
      placeholder: hintText,
      onChanged: onChanged,
      onSuffixTap: () {
        controller.clear();
        onChanged?.call('');
      },
    );
  }
}
