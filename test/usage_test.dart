import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/usage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sink implements UsageSink {
  final enabled = <bool>[];
  final sent = <String>[];
  bool works = true;

  @override
  Future<bool> setEnabled(bool v) async {
    enabled.add(v);
    return works;
  }

  @override
  Future<void> log(String name, Map<String, Object> data) async => sent.add(name);

  @override
  Future<void> reset() async => sent.add('reset');
}

void main() {
  late _Sink sink;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sink = _Sink();
  });

  test('Avrupa: izin verilmeden hiçbir şey gönderilmez, verilince bekleyenler gider', () async {
    final u = Usage(sink: sink, country: 'DE');
    u.log('welcome_done');
    await u.load();
    expect(u.shouldAsk, isTrue);
    expect(u.on, isFalse);
    expect(sink.sent, isEmpty);
    expect(sink.enabled, isNot(contains(true)));
    await u.choose(true);
    expect(sink.sent, ['welcome_done']);
    expect(u.shouldAsk, isFalse);
  });

  test('Avrupa: reddedilince bekleyenler silinir ve karar hatırlanır', () async {
    final u = Usage(sink: sink, country: 'FR');
    await u.load();
    u.log('lesson_start');
    await u.choose(false);
    u.log('lesson_done');
    await u.firebaseReady();
    expect(sink.sent, isEmpty);
    expect(sink.enabled.last, isFalse);
    final again = Usage(sink: sink, country: 'FR');
    await again.load();
    expect(again.shouldAsk, isFalse);
    expect(again.on, isFalse);
  });

  test('Diğer ülkeler: bölge doğrulanana kadar beklenir, sonra sorulmadan açılır ve kapatılabilir', () async {
    final u = Usage(sink: sink, country: 'TR');
    await u.load();
    u.log('pro_view');
    expect(u.on, isFalse);
    expect(sink.sent, isEmpty);
    await u.setRegion(mustAsk: false);
    expect(u.shouldAsk, isFalse);
    expect(sink.sent, ['pro_view']);
    await u.choose(false);
    u.log('pro_tap');
    expect(sink.sent, ['pro_view']);
    expect(sink.enabled.last, isFalse);
  });

  test('Google Avrupa derse cihaz ülkesi başka olsa da izin sorulur', () async {
    final u = Usage(sink: sink, country: 'TR');
    await u.load();
    await u.setRegion(mustAsk: true);
    expect(u.shouldAsk, isTrue);
    expect(sink.enabled, isNot(contains(true)));
  });

  test('Firebase hazır değilse açma yeniden denenir, olaylar kaybolmaz', () async {
    sink.works = false;
    final u = Usage(sink: sink, country: 'US');
    await u.load();
    await u.setRegion(mustAsk: false);
    u.log('unit_done');
    expect(sink.sent, isEmpty);
    sink.works = true;
    await u.firebaseReady();
    expect(sink.sent, ['unit_done']);
  });
}
