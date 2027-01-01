import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// İnen güncellemenin (inen, toplam) bayt sayısı; bilinmiyorsa null.
/// Shorebird'ün paketi ilerleme vermez: sayılar güncelleyicinin kendi kayıtlarından okunur
/// (shorebirdtech/updater, cache/lifecycle.rs). Düzen ileride değişirse null döner, ekran MB göstermeden çalışır.
Future<(int, int)?> readUpdateProgress() async {
  try {
    final files = await getApplicationSupportDirectory();
    final cache = await getTemporaryDirectory();
    return progressIn(Directory('${files.path}/shorebird_updater'), Directory('${cache.path}/shorebird_updater'));
  } catch (_) {
    return null;
  }
}

(int, int)? progressIn(Directory storage, Directory cache) {
  (int, int)? best;
  var newest = -1;
  try {
    if (!storage.existsSync()) return null;
    for (final app in storage.listSync().whereType<Directory>()) {
      final patches = Directory('${app.path}/patches');
      if (!patches.existsSync()) continue;
      for (final patch in patches.listSync().whereType<Directory>()) {
        final n = int.tryParse(patch.uri.pathSegments.lastWhere((s) => s.isNotEmpty));
        if (n == null || n <= newest) continue;
        final p = _patch(patch, File('${cache.path}/${_name(app)}/downloads/$n'));
        if (p != null) (best, newest) = (p, n);
      }
    }
  } catch (_) {
    return null; // Dosya okunurken taşınmış olabilir; bir sonraki turda yeniden bakılır.
  }
  return best;
}

String _name(Directory d) => d.uri.pathSegments.lastWhere((s) => s.isNotEmpty);

(int, int)? _patch(Directory dir, File download) {
  var done = 0, total = 0;
  final state = File('${dir.path}/state.json');
  if (state.existsSync()) {
    final s = jsonDecode(state.readAsStringSync()) as Map;
    if (s['kind'] == 'Downloading') {
      final size = s['expected_size'];
      if (size is! int) return null;
      total += size;
      done += download.existsSync() ? download.lengthSync().clamp(0, size) : 0;
    } else if (s['kind'] == 'Downloaded') {
      total += s['size'] as int;
      done += s['size'] as int;
    }
  }
  // Görseller koddan sonra iner; boyutları listede yazar.
  final manifest = File('${dir.path}/assets.staging/manifest.json');
  if (manifest.existsSync()) {
    final assets = (jsonDecode(manifest.readAsStringSync()) as Map)['assets'] as Map;
    for (final e in assets.entries) {
      final size = (e.value as Map)['size'] as int;
      final f = File('${dir.path}/assets.staging/files/${e.key}');
      total += size;
      done += f.existsSync() ? f.lengthSync().clamp(0, size) : 0;
    }
  }
  return total == 0 ? null : (done, total);
}
