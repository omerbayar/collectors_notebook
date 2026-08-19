import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Ana ekrandaki bölüm başlıkları (opsiyonel "Tümünü gör" aksiyonuyla).
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(foregroundColor: colors.accent),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
