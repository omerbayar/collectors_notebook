import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// iOS'un "inset grouped" liste düzenini taklit eden bölüm kartı.
///
/// Form ve detay ekranlarının temel yapı taşı: isteğe bağlı büyük harf bir
/// başlık, ardından [InsetRow]'ların hairline ayırıcılarla bölündüğü tek bir
/// yuvarlatılmış kart.
class InsetSection extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  final EdgeInsetsGeometry margin;

  const InsetSection({
    super.key,
    this.title,
    required this.children,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 20),
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    return Padding(
      padding: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(
                title!.toUpperCase(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.inkSecondary,
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.separator, width: 0.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) Divider(height: 0.5, thickness: 0.5, color: colors.separator, indent: 16),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// [InsetSection] içinde kullanılan tek bir satır: etiket / değer / oklu
/// gezinme veya özel bir trailing widget. Minimum 44pt dokunma yüksekliği.
class InsetRow extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? trailing;
  final Widget? leadingIcon;
  final VoidCallback? onTap;
  final bool showChevron;
  final Color? valueColor;

  const InsetRow({
    super.key,
    required this.label,
    this.value,
    this.trailing,
    this.leadingIcon,
    this.onTap,
    this.showChevron = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (leadingIcon != null) ...[leadingIcon!, const SizedBox(width: 12)],
            Expanded(
              child: Text(label, style: theme.textTheme.bodyLarge),
            ),
            if (value != null) ...[
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  value!,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: valueColor ?? colors.inkSecondary,
                  ),
                ),
              ),
            ],
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            if (showChevron) ...[
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 20, color: colors.inkSecondary),
            ],
          ],
        ),
      ),
    );

    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }
}

/// İçine serbest bir widget (metin alanı, switch vb.) yerleştirmek için
/// hairline padding'i olan boş bir satır kabuğu.
class InsetFieldRow extends StatelessWidget {
  final Widget child;

  const InsetFieldRow({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: child,
      ),
    );
  }
}
