# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Proje

Koleksiyoner Kayıt Defteri (`collectors_notebook`) — kitap, Lego, Hot Wheels ve muhtelif koleksiyon
parçalarını takip etmek için tamamen çevrimdışı çalışan bir Flutter uygulaması. Arayüz dili ve tüm
kullanıcıya yönelik metinler Türkçe'dir (`Locale('tr', 'TR')`); kod içi kimlik adları İngilizce, kod
yorumları Türkçe'dir — yeni kod eklerken bu kalıbı koru.

## Sık Kullanılan Komutlar

```bash
flutter pub get               # bağımlılıkları kur
flutter run                   # bağlı cihazda/emülatörde çalıştır
flutter analyze                # statik analiz (flutter_lints kuralları, analysis_options.yaml)
flutter test                  # tüm testleri çalıştır
flutter test test/widget_test.dart                          # tek dosya
flutter test test/widget_test.dart --plain-name "test adı"  # tek test
flutter build apk / ios / macos / web   # platforma göre build
```

Test dizini şu an tek bir duman (smoke) testi içeriyor (`test/widget_test.dart`); state
yönetimi paketi kullanılmadığından widget testleri doğrudan `CollectorsNotebookApp` üzerinden
kurulur ve Hive için geçici bir dizinde (`Directory.systemTemp.createTemp`) izole bir kutu açılır.
`pumpAndSettle()` yerine sabit sayıda `pump()` çağrısı kullanılıyor — bilinen bir animasyon zinciri
"no more frames scheduled" durumuna hiç ulaşmıyor; yeni widget testleri yazarken aynı deseni izle.

## Mimari

**Katmansız, tek yönlü basit mimari** — ayrı bir state management paketi (Provider/Bloc/Riverpod)
yok. Bunun yerine:

- `lib/data/collection_repository.dart` — tüm CRUD/sorgu mantığının tek merkezi. `CollectionRepository`,
  ham bir `Hive.Box<Map>` üzerine ince bir katman; her ürün `CollectionItem.toMap()`/`fromMap()` ile
  serileştirilir/deserileştirilir (kod üretimi/`build_runner` yok, elle yazılmış map dönüşümleri).
- Widget'lar reaktiviteyi `ValueListenableBuilder` + `repository.box.listenable()` ile elde eder;
  kutuya her `put`/`delete` işlemi dinleyen tüm ekranları otomatik yeniden çizer. Yeni bir ekran
  koleksiyon verisini göstermeli/güncellemeliyse aynı deseni kullan — ayrı bir global state
  gerekmiyor.
- `CollectionRepository` tek bir örnek olarak `main()` içinde oluşturulur ve widget ağacı boyunca
  constructor parametresi olarak (`repository: ...`) aşağı aktarılır — `InheritedWidget`/servis
  bulucu (service locator) yok.
- `lib/models/` — saf veri sınıfları: `CollectionItem` (immutable, `copyWith` bir sentinel nesnesiyle
  null'lanabilir alanları destekler), `CollectionCategory` (sabit dahili kategoriler:
  `books`/`lego`/`hotWheels`/`other`, artı kullanıcı tanımlı serbest metin kategori id'leri —
  `CollectionCategory.byId()` bilinmeyen id'ler için otomatik bir "diğer" görünümü üretir),
  `ItemCondition` enum'u (mint/good/fair/poor).
- `lib/data/image_storage.dart` — `image_picker` ile seçilen fotoğrafları uygulamanın kalıcı belge
  dizinine (`path_provider`) kopyalar; `image_picker`'ın geçici dosya yolu sistem tarafından
  silinebileceğinden asla doğrudan saklanmaz.
- `lib/screens/root_shell.dart` — alt gezinme çubuğunu barındıran kök widget; sekmeler arasında
  `IndexedStack` ile geçiş yapılır (state korunur). Sekmeler: Ana Sayfa, Kategoriler, Favoriler,
  İstek Listesi. Yeni ürün ekleme her zaman `AddEditItemScreen`'e push edilen bir
  `FloatingActionButton` üzerinden yapılır.
- `lib/screens/add_edit_item_screen.dart` — tek form hem ekleme hem düzenleme için kullanılır
  (`editingItem` null ise ekleme modu). Kullanıcı dahili kategorilerden birini seçebilir ya da
  serbest metin girip özel bir kategori oluşturabilir (`_customCategorySelected` bayrağı).
- Ekranlar arası gezinme düz `Navigator.push(MaterialPageRoute(...))` ile yapılır; adlandırılmış
  route/router paketi yok.
- `lib/theme/app_theme.dart` — Material 3, `ColorScheme.fromSeed` ile tek bir mercan/amber tohum
  renginden (`AppTheme.seed`) türetilmiş light/dark temalar. Ek font bağımlılığı eklenmemiştir
  (çevrimdışı güvenilirlik için platformun sistem fontu kullanılır).

## Yerelleştirme

Uygulama sabit olarak `tr_TR` locale'inde çalışır (`flutter_localizations` + `intl`). `main()`
içinde `initializeDateFormatting('tr_TR', null)` çağrılmadan tarih formatlama (`DateFormat`,
`NumberFormat.currency`) hata verir — yeni giriş noktaları eklerken bunu koru.
