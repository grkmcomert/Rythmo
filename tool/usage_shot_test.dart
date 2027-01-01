// İzin penceresinin görüntüsü: flutter test tool/usage_shot_test.dart  ->  build/usage_shots/*.png
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/screens_usage.dart';
import 'package:rythmo/theme.dart';

void main() {
  testWidgets('izin penceresi', (t) async {
    await t.runAsync(() async {
      for (final (fam, path) in [
        ('Nunito', 'assets/fonts/Nunito.ttf'),
        ('MaterialIcons', '${Platform.environment['USERPROFILE']}/dev/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf'),
      ]) {
        await (FontLoader(fam)..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())))).load();
      }
    });
    Directory('build/usage_shots').createSync(recursive: true);
    t.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final key = GlobalKey();
    for (final lang in ['tr', 'de']) {
      Lang.i.debugUse(lang, lang == 'tr' ? {} : (jsonDecode(File('assets/i18n/$lang.json').readAsStringSync()) as Map).cast());
      await t.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          home: ColoredBox(color: C.bg, child: ColoredBox(color: Colors.black54, child: UsageDialog(key: UniqueKey()))),
        ),
      ));
      for (final e in find.byType(Image).evaluate()) {
        await t.runAsync(() => precacheImage((e.widget as Image).image, e));
      }
      await t.pump(const Duration(seconds: 1));
      await t.runAsync(() async {
        final img = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1.5);
        final b = await img.toByteData(format: ui.ImageByteFormat.png);
        File('build/usage_shots/$lang.png').writeAsBytesSync(b!.buffer.asUint8List());
      });
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });
}
