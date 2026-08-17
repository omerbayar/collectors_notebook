import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Galeriden/kameradan seçilen ürün fotoğraflarını uygulamanın kalıcı
/// belge dizinine kopyalayıp yolunu döndürür. `image_picker`'ın verdiği
/// geçici dosya, sistem tarafından silinebileceği için doğrudan
/// saklanmaz.
class ImageStorage {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickAndStore({required ImageSource source}) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final Directory appDir = await getApplicationDocumentsDirectory();
    final String itemsDir = p.join(appDir.path, 'collection_photos');
    await Directory(itemsDir).create(recursive: true);

    final String fileName =
        '${DateTime.now().microsecondsSinceEpoch}${p.extension(picked.path)}';
    final String destPath = p.join(itemsDir, fileName);

    await File(picked.path).copy(destPath);
    return destPath;
  }

  static Future<void> deleteIfExists(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
