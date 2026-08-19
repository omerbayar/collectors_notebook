// Koleksiyoner Kayıt Defteri için duman testleri: uygulama açılışta
// çökmeden ana ekranı ve alt gezinme çubuğunu gösterebilmeli; ayrıca
// ızgara/liste geçişi, sıralama eylem sayfası ve kaydırarak silme + geri
// alma akışları temel düzeyde doğrulanır.

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:collectors_notebook/data/app_settings.dart';
import 'package:collectors_notebook/data/collection_repository.dart';
import 'package:collectors_notebook/main.dart';
import 'package:collectors_notebook/models/category.dart';
import 'package:collectors_notebook/models/collection_item.dart';
import 'package:collectors_notebook/widgets/item_card.dart';
import 'package:collectors_notebook/widgets/item_row.dart';

/// `pumpAndSettle()` kullanılmıyor: tab bar blur'u ve bilinmeyen bir kaynaktan
/// süregelen bir animasyon zinciri "no more frames scheduled" durumuna hiç
/// ulaşmıyor. Sabit sayıda pump ile birkaç kare ilerletmek yeterli.
Future<void> _pumpFrames(WidgetTester tester, {int times = 10}) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR', null);
  });

  late Directory tempDir;
  late Box<Map> box;
  late CollectionRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('collectors_notebook_test');
    Hive.init(tempDir.path);
    box = await Hive.openBox<Map>(CollectionRepository.boxName);
    repository = CollectionRepository(box);
  });

  tearDown(() async {
    // Not: kaydırarak silme testinde widget'ın onDismissed'i içinde
    // beklenmeyen (fire-and-forget) bir kutu yazması tetikleniyor. Bu yazma
    // AutomatedTestWidgetsFlutterBinding'in FakeAsync zone'u içinde
    // başlatıldığından, altındaki gerçek disk G/Ç tamamlanma sinyali normal
    // olay döngüsüne asla ulaşamıyor ve box.close() süresiz asılı kalabiliyor.
    // Test sürecinin sonunda geçici dizin zaten tamamen silineceğinden,
    // kapatmayı bir zaman aşımıyla koruyup takılırsa vazgeçmek güvenli.
    await box.close().timeout(const Duration(seconds: 3), onTimeout: () {});
    await tempDir.delete(recursive: true);
  });

  testWidgets('Ana ekran ve alt gezinme çubuğu açılışta görünür', (tester) async {
    await tester.pumpWidget(CollectorsNotebookApp(
      repository: repository,
      settings: AppSettings.inMemory(),
    ));
    await _pumpFrames(tester);

    final tabBar = find.byType(CupertinoTabBar);
    expect(tabBar, findsOneWidget);
    expect(find.descendant(of: tabBar, matching: find.text('Ana Sayfa')), findsOneWidget);
    expect(find.descendant(of: tabBar, matching: find.text('Kategoriler')), findsOneWidget);
    expect(find.descendant(of: tabBar, matching: find.text('Favoriler')), findsOneWidget);
    expect(find.descendant(of: tabBar, matching: find.text('İstek Listesi')), findsOneWidget);
  });

  testWidgets('Favoriler sekmesinde ızgara/liste geçişi kart tipini değiştirir', (tester) async {
    // Not: gerçek disk G/Ç'si (Hive yazması) testWidgets gövdesi içinde
    // doğrudan await edilirse AutomatedTestWidgetsFlutterBinding'in test
    // zone'unda süresiz asılı kalır — hiçbir pump() araya girmediği için
    // dahili zamanlayıcı hiç tetiklenmez. tester.runAsync bu zone'dan çıkıp
    // gerçek olay döngüsünde çalışmasını sağlar.
    await tester.runAsync(() => repository.addItem(CollectionItem(
          id: 'item-1',
          name: 'Test Ürünü',
          categoryId: CollectionCategory.books.id,
          isFavorite: true,
          createdAt: DateTime(2026, 1, 1),
        )));

    await tester.pumpWidget(CollectorsNotebookApp(
      repository: repository,
      settings: AppSettings.inMemory(),
    ));
    await _pumpFrames(tester);

    final tabBar = find.byType(CupertinoTabBar);
    await tester.tap(find.descendant(of: tabBar, matching: find.text('Favoriler')));
    await _pumpFrames(tester);

    // Varsayılan görünüm ızgara: ItemCard görünür, ItemRow görünmez.
    expect(find.byType(ItemCard), findsOneWidget);
    expect(find.byType(ItemRow), findsNothing);

    await tester.tap(find.byIcon(CupertinoIcons.list_bullet));
    await _pumpFrames(tester);

    // Liste moduna geçince ItemRow görünür, ItemCard kalkar.
    expect(find.byType(ItemRow), findsOneWidget);
    expect(find.byType(ItemCard), findsNothing);
  });

  testWidgets('Sıralama düğmesi eylem sayfasını açar ve seçim uygulanır', (tester) async {
    await tester.runAsync(() async {
      await repository.addItem(CollectionItem(
        id: 'item-1',
        name: 'Zebra Kitabı',
        categoryId: CollectionCategory.books.id,
        isFavorite: true,
        createdAt: DateTime(2026, 1, 1),
      ));
      await repository.addItem(CollectionItem(
        id: 'item-2',
        name: 'Adana Kitabı',
        categoryId: CollectionCategory.books.id,
        isFavorite: true,
        createdAt: DateTime(2026, 1, 2),
      ));
    });

    await tester.pumpWidget(CollectorsNotebookApp(
      repository: repository,
      settings: AppSettings.inMemory(),
    ));
    await _pumpFrames(tester);

    final tabBar = find.byType(CupertinoTabBar);
    await tester.tap(find.descendant(of: tabBar, matching: find.text('Favoriler')));
    await _pumpFrames(tester);

    await tester.tap(find.text('Son eklenen'));
    await _pumpFrames(tester);

    expect(find.byType(CupertinoActionSheet), findsOneWidget);
    expect(find.text('İsim (A-Z)'), findsOneWidget);

    await tester.tap(find.text('İsim (A-Z)'));
    await _pumpFrames(tester);

    expect(find.byType(CupertinoActionSheet), findsNothing);
    expect(find.text('İsim (A-Z)'), findsOneWidget);
  });

  testWidgets('Sola kaydırma silme onayı ister ve geri alma kaydı geri getirir', (tester) async {
    await tester.runAsync(() => repository.addItem(CollectionItem(
          id: 'item-1',
          name: 'Silinecek Ürün',
          categoryId: CollectionCategory.books.id,
          isFavorite: true,
          createdAt: DateTime(2026, 1, 1),
        )));

    await tester.pumpWidget(CollectorsNotebookApp(
      repository: repository,
      settings: AppSettings.inMemory(),
    ));
    await _pumpFrames(tester);

    final tabBar = find.byType(CupertinoTabBar);
    await tester.tap(find.descendant(of: tabBar, matching: find.text('Favoriler')));
    await _pumpFrames(tester);

    await tester.tap(find.byIcon(CupertinoIcons.list_bullet));
    await _pumpFrames(tester);

    expect(find.byType(ItemRow), findsOneWidget);

    await tester.drag(find.byKey(const ValueKey('item-1')), const Offset(-500, 0));
    await _pumpFrames(tester);

    expect(find.byType(CupertinoAlertDialog), findsOneWidget);

    await tester.tap(find.text('Sil').last);
    await _pumpFrames(tester);

    expect(repository.getById('item-1'), isNull);
    expect(find.text('Geri al'), findsOneWidget);

    await tester.tap(find.text('Geri al'));
    await _pumpFrames(tester);

    expect(repository.getById('item-1'), isNotNull);
  });
}
