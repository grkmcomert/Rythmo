import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dil yönetimi: cihaz Türkçe ise Türkçe, değilse İngilizce başlar; ayarlardan değiştirilebilir.
class Lang extends ChangeNotifier {
  Lang._();
  static final Lang i = Lang._();

  String code = 'en';
  bool get en => code != 'tr';

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getString('lang');
    if (saved == 'tr' || saved == 'en') {
      code = saved!;
    } else {
      code = PlatformDispatcher.instance.locale.languageCode == 'tr' ? 'tr' : 'en';
    }
  }

  Future<void> set(String c) async {
    code = c;
    final p = await SharedPreferences.getInstance();
    await p.setString('lang', c);
    notifyListeners();
  }
}

/// Satır içi çeviri: t('Türkçe', 'English').
String t(String tr, String en) => Lang.i.en ? en : tr;
