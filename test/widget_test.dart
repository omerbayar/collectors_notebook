// Koleksiyoner Kayıt Defteri için temel duman testi: uygulama açılışta
// çökmeden ana ekranı ve alt gezinme çubuğunu gösterebilmeli.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:collectors_notebook/data/collection_repository.dart';
import 'package:collectors_notebook/main.dart';

void main() {
  testWidgets('Ana ekran ve alt gezinme çubuğu açılışta görünür', (WidgetTester tester) async {
    final tempDir = await Directory.systemTemp.createTemp('collectors_notebook_test');
    Hive.init(tempDir.path);
    final box = await Hive.openBox<Map>(CollectionRepository.boxName);

    await tester.pumpWidget(CollectorsNotebookApp(repository: CollectionRepository(box)));
    // pumpAndSettle() kullanılmıyor: bilinmeyen bir kaynaktan sürekli devam
    // eden bir animasyon/rebuild zinciri "no more frames scheduled" durumuna
    // hiç ulaşmıyor. Sabit sayıda pump ile birkaç kare ilerletmek yeterli.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text('Kategoriler'), findsOneWidget);
    expect(find.text('Favoriler'), findsOneWidget);
    expect(find.text('İstek Listesi'), findsOneWidget);

    await box.close();
    await tempDir.delete(recursive: true);
  });
}
