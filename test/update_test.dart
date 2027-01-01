// Açılış güncellemesi: ekran ne zaman açılır, MB nereden okunur, bitince/takılınca ne olur, yazılar 37 dilde sığar mı.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/app_update.dart';
import 'package:rythmo/l10n.dart';
import 'package:rythmo/screens_update.dart';
import 'package:rythmo/update_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

class FakeUpdater implements ShorebirdUpdater {
  FakeUpdater(this.status, {this.next = 0});
  UpdateStatus status;
  int next;
  bool hang = false, fail = false;
  @override
  bool get isAvailable => true;
  @override
  Future<UpdateStatus> checkForUpdate({UpdateTrack? track}) => hang ? Completer<UpdateStatus>().future : Future.value(status);
  @override
  Future<Patch?> readCurrentPatch() async => null;
  @override
  Future<Patch?> readNextPatch() async => next == 0 ? null : Patch(number: next);
  @override
  Future<void> update({UpdateTrack? track}) async {
    if (fail) throw const UpdateException(message: 'x', reason: UpdateFailureReason.downloadFailed);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => Lang.i.debugUse('en', {}));

  test('Ekran yalnız Android\'de ve güncelleme varken açılır', () async {
    expect(await AppUpdate(updater: FakeUpdater(UpdateStatus.outdated)).needed(), isTrue);
    expect(await AppUpdate(updater: FakeUpdater(UpdateStatus.upToDate)).needed(), isFalse);
    expect(await AppUpdate(updater: FakeUpdater(UpdateStatus.restartRequired, next: 3)).needed(), isTrue);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(await AppUpdate(updater: FakeUpdater(UpdateStatus.outdated)).needed(), isFalse);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Yanıt gelmezse 4 saniyede vazgeçilir', (tester) async {
    bool? r;
    AppUpdate(updater: FakeUpdater(UpdateStatus.outdated)..hang = true).needed().then((v) => r = v);
    await tester.pump(const Duration(seconds: 5));
    expect(r, isFalse);
  });

  test('Aynı yama için ikinci kez yeniden başlatılmaz', () async {
    var n = 0;
    final u = AppUpdate(updater: FakeUpdater(UpdateStatus.restartRequired, next: 3), restart: () async => n++);
    await u.restart();
    await u.restart();
    expect(n, 1);
    expect(await u.needed(), isFalse);
  });

  test('İnen ve toplam boyut Shorebird kayıtlarından okunur', () {
    final d = Directory.systemTemp.createTempSync('upd');
    addTearDown(() => d.deleteSync(recursive: true));
    final s = Directory('${d.path}/s'), c = Directory('${d.path}/c');
    File f(String p) => File('${d.path}/$p')..createSync(recursive: true);
    expect(progressIn(s, c), isNull);
    f('s/app/patches/1/state.json').writeAsStringSync(jsonEncode({'kind': 'Installed', 'size': 9}));
    f('s/app/patches/2/state.json').writeAsStringSync(jsonEncode({'kind': 'Downloading', 'url': '', 'hash': ''}));
    expect(progressIn(s, c), isNull);
    f('s/app/patches/2/state.json').writeAsStringSync(jsonEncode({'kind': 'Downloading', 'expected_size': 1000}));
    f('c/app/downloads/2').writeAsBytesSync(List.filled(400, 0));
    expect(progressIn(s, c), (400, 1000));
    f('s/app/patches/2/state.json').writeAsStringSync(jsonEncode({'kind': 'Downloaded', 'size': 1000}));
    f('s/app/patches/2/assets.staging/manifest.json').writeAsStringSync(jsonEncode({
      'version': 1,
      'assets': {'assets/a.png': {'hash': 'h', 'size': 500}, 'assets/b.png': {'hash': 'h', 'size': 300}},
    }));
    f('s/app/patches/2/assets.staging/files/assets/a.png').writeAsBytesSync(List.filled(500, 0));
    expect(progressIn(s, c), (1500, 1800));
  });

  const mb = 1024 * 1024;
  Future<void> show(WidgetTester t, AppUpdate u, VoidCallback go, {Size size = const Size(390, 844)}) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(
      child: MaterialApp(debugShowCheckedModeBanner: false, home: UpdateScreen(key: UniqueKey(), update: u, onContinue: go)),
    ));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
  }

  testWidgets('İner, biter, yeniden başlatır', (tester) async {
    Lang.i.debugUse('tr', {});
    final f = FakeUpdater(UpdateStatus.outdated);
    (int, int)? p = (mb, 4 * mb);
    var restarts = 0, entered = 0;
    await show(tester, AppUpdate(updater: f, read: () async => p, restart: () async => restarts++), () => entered++);
    expect(find.text('3,0 MB kaldı'), findsOneWidget);
    f.next = 1;
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Güncelleme tamamlandı'), findsOneWidget);
    expect(restarts, 0);
    await tester.pump(const Duration(seconds: 2));
    expect((restarts, entered), (1, 0));
    await tester.pump(const Duration(seconds: 4));
    expect(entered, 1, reason: 'yeniden başlatma olmazsa uygulama açılır');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('İndirme hata verirse uygulama açılır', (tester) async {
    var entered = 0;
    await show(tester, AppUpdate(updater: FakeUpdater(UpdateStatus.outdated)..fail = true, read: () async => null), () => entered++);
    await tester.pump(const Duration(seconds: 1));
    expect(entered, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Yazılar 37 dilde dar ekranda sığar ve çevrilidir', (tester) async {
    for (final l in kAllLangs) {
      SharedPreferences.setMockInitialValues({});
      Lang.i.debugUse(l.code, l.code == 'tr' || l.code == 'en' ? {} : (jsonDecode(File('assets/i18n/${l.code}.json').readAsStringSync()) as Map).cast());
      if (l.code != 'en') {
        for (final s in ['Updating the app', 'Just a moment, please.', '{0} MB left', 'Update complete', 'Restarting the app…']) {
          if (l.code != 'tr') expect(tx(s), isNot(s), reason: l.code);
        }
      }
      final f = FakeUpdater(UpdateStatus.outdated);
      await show(tester, AppUpdate(updater: f, read: () async => (mb, 13 * mb), restart: () async {}), () {}, size: const Size(320, 568));
      expect(tester.takeException(), isNull, reason: l.code);
      f.next = 1;
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 800));
      expect(tester.takeException(), isNull, reason: l.code);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    }
  });
}
