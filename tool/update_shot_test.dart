// Güncelleme ekranının görüntüsü: flutter test tool/update_shot_test.dart  ->  build/update_shots/*.png
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/app_update.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/screens_update.dart';

class _Shot extends AppUpdate {
  _Shot(UpdatePhase p) {
    phase = p;
    doneBytes = 5400000;
    totalBytes = 8800000;
  }
  @override
  Future<void> run() => Future.delayed(const Duration(days: 1));
}

void main() {
  testWidgets('güncelleme ekranı', (t) async {
    Future<void> font(String fam, String path) async {
      if (File(path).existsSync()) await (FontLoader(fam)..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())))).load();
    }

    await t.runAsync(() async {
      await font('Nunito', 'assets/fonts/Nunito.ttf');
      await font('MaterialIcons', '${Platform.environment['USERPROFILE']}/dev/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
      await font('NotoSansArabic', 'C:/Windows/Fonts/segoeui.ttf');
    });
    Directory('build/update_shots').createSync(recursive: true);
    t.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final key = GlobalKey();
    for (final (lang, phase) in [('tr', UpdatePhase.downloading), ('tr', UpdatePhase.done), ('de', UpdatePhase.downloading), ('ar', UpdatePhase.downloading)]) {
      Lang.i.debugUse(lang, lang == 'tr' ? {} : (jsonDecode(File('assets/i18n/$lang.json').readAsStringSync()) as Map).cast());
      await t.pumpWidget(RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(textDirection: Lang.i.rtl ? TextDirection.rtl : TextDirection.ltr, child: UpdateScreen(key: UniqueKey(), update: _Shot(phase), onContinue: () {})),
        ),
      ));
      for (var n = 0; n < 12; n++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.runAsync(() async {
        final img = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1);
        final b = await img.toByteData(format: ui.ImageByteFormat.png);
        File('build/update_shots/${lang}_${phase.name}.png').writeAsBytesSync(b!.buffer.asUint8List());
      });
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(days: 2));
  });
}
