import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// `CupertinoDatePicker`'ı Vazgeç/Tamam çubuğuyla alttan modal açar; seçilen
/// tarihi döndürür, iptal edilirse `null`.
Future<DateTime?> showIosDatePicker(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  final colors = context.appColors;
  var selected = initialDate ?? DateTime.now();
  return showCupertinoModalPopup<DateTime?>(
    context: context,
    builder: (sheetContext) {
      return Container(
        height: 320,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('Vazgeç'),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                  ),
                  CupertinoButton(
                    child: const Text('Tamam', style: TextStyle(fontWeight: FontWeight.w600)),
                    onPressed: () => Navigator.of(sheetContext).pop(selected),
                  ),
                ],
              ),
              Divider(height: 0.5, thickness: 0.5, color: colors.separator),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: selected,
                  minimumDate: firstDate,
                  maximumDate: lastDate,
                  onDateTimeChanged: (value) => selected = value,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Basit bir eylem sayfası: [actions] içindeki her `(etiket, yıkıcı mı)`
/// çifti bir buton olur; dönen değer seçilen indeks, iptalde `null`.
Future<int?> showIosActionSheet(
  BuildContext context, {
  String? title,
  String? message,
  required List<(String label, bool destructive)> actions,
  String cancelLabel = 'Vazgeç',
}) {
  return showCupertinoModalPopup<int?>(
    context: context,
    builder: (sheetContext) => CupertinoActionSheet(
      title: title != null ? Text(title) : null,
      message: message != null ? Text(message) : null,
      actions: [
        for (var i = 0; i < actions.length; i++)
          CupertinoActionSheetAction(
            isDestructiveAction: actions[i].$2,
            onPressed: () => Navigator.of(sheetContext).pop(i),
            child: Text(actions[i].$1),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.of(sheetContext).pop(),
        child: Text(cancelLabel),
      ),
    ),
  );
}

/// Yıkıcı bir işlem için standart onay diyaloğu (ör. silme). `true` = onay.
Future<bool?> showIosDeleteConfirm(
  BuildContext context, {
  required String title,
  String? message,
  String confirmLabel = 'Sil',
  String cancelLabel = 'Vazgeç',
}) {
  return showCupertinoDialog<bool>(
    context: context,
    builder: (dialogContext) => CupertinoAlertDialog(
      title: Text(title),
      content: message != null ? Text(message) : null,
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(cancelLabel),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}

/// Bir kaydı geri almak için "Geri al" aksiyonlu tema uyumlu SnackBar.
void showUndoSnack(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'Geri al', onPressed: onUndo),
      ),
    );
}
