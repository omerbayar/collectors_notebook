import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Büyük başlıklı ekranlarda (Ana Sayfa, Kategoriler, Favoriler, İstek
/// Listesi, Kategori Detayı) kullanılan ortak sliver navigasyon çubuğu.
///
/// [CupertinoSliverNavigationBar] MaterialApp içinde de çalışır: renkler
/// `CupertinoTheme.of(context)` üzerinden otomatik olarak ambient Material
/// temasından türetilir.
class IosLargeTitleBar extends StatelessWidget {
  final String title;
  final String? previousPageTitle;
  final Widget? trailing;

  const IosLargeTitleBar({
    super.key,
    required this.title,
    this.previousPageTitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return CupertinoSliverNavigationBar(
      largeTitle: Text(title),
      previousPageTitle: previousPageTitle,
      trailing: trailing,
      backgroundColor: colors.canvas.withValues(alpha: 0.86),
      border: Border(bottom: BorderSide(color: colors.separator, width: 0.5)),
      stretch: true,
    );
  }
}

/// Nav bar'ın sağında kullanılan standart "ekle" düğmesi.
class IosNavAddButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String semanticLabel;

  const IosNavAddButton({
    super.key,
    required this.onPressed,
    this.semanticLabel = 'Yeni ürün ekle',
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 44),
      onPressed: onPressed,
      child: Semantics(
        label: semanticLabel,
        button: true,
        child: Icon(CupertinoIcons.add, color: context.appColors.accent),
      ),
    );
  }
}

/// Modal / alt sayfa ekranlarında (ekle-düzenle formu, kategori seçici)
/// kullanılan sabit yükseklikli navigasyon çubuğu. `Scaffold.appBar`
/// parametresine doğrudan verilebilir çünkü [CupertinoNavigationBar]
/// [ObstructingPreferredSizeWidget] uygular.
CupertinoNavigationBar iosModalNavBar(
  BuildContext context, {
  required String title,
  required Widget leading,
  required Widget trailing,
}) {
  final colors = context.appColors;
  return CupertinoNavigationBar(
    middle: Text(title, style: Theme.of(context).textTheme.titleMedium),
    leading: leading,
    trailing: trailing,
    backgroundColor: colors.canvas,
    border: Border(bottom: BorderSide(color: colors.separator, width: 0.5)),
  );
}
