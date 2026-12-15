// Build a local review entry point without changing the release assets.
import 'dart:convert';
import 'dart:io';

import '../lib/expanded_locale_codes.dart';
import 'i18n_apply.dart' show appParts, readAppTranslations;

void main(List<String> args) {
  if (args.length == 1 && args.single == '--all') {
    args = kDraftCatalogCodes.toList();
  }
  if (args.isEmpty || !args.every(kDraftCatalogCodes.contains)) {
    throw ArgumentError(
      'Specify --all or one or more drafts from ${kDraftCatalogCodes.join(", ")}.',
    );
  }
  final root = File.fromUri(Platform.script).parent.parent.path;
  final catalog =
      jsonDecode(File('$root/i18n/rework_catalog.json').readAsStringSync())
          as List;
  final drafts = readDrafts(args, catalog, root: root);
  final data = base64Encode(utf8.encode(jsonEncode(drafts)));
  final target = File('$root/build/review_locales.dart');
  target.parent.createSync(recursive: true);
  target.writeAsStringSync("""
import 'dart:convert';
import 'package:rythmo/main.dart' as app;
import 'package:rythmo/l10n.dart';
Future<void> main() async {
  final data = jsonDecode(utf8.decode(base64Decode('$data'))) as Map;
  installLocaleReview(data.cast<String, Map<String, Object?>>());
  await app.main();
  await Lang.i.set(data.keys.first as String);
}
""");
  stdout.writeln('flutter run -t build/review_locales.dart');
}

Map<String, Map<String, Object?>> readDrafts(
  Iterable<String> codes,
  List catalog, {
  String root = '.',
}) {
  final keys = {
    for (final part in appParts)
      part: {
        for (final r in catalog)
          if (r['part'] == part) r['k'] as String,
      },
  };
  return {
    for (final code in codes.toSet())
      code: readAppTranslations(root, code, keys),
  };
}
