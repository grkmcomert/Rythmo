import 'package:flutter/material.dart';
import 'cloud.dart';
import 'course.dart';
import 'l10n.dart';
import 'mascot.dart';
import 'screens_pro.dart';
import 'state.dart';
import 'theme.dart';

/// Kullanıcı adı denetimi. Geçerliyse null, değilse kullanıcıya gösterilecek hata metni.
String? nameError(String raw) {
  final n = raw.trim();
  if (n.length < 2) return t('Adın en az 2 karakter olsun.', 'It must be at least 2 characters.');
  if (n.length > 16) return t('Adın en çok 16 karakter olsun.', 'It can be at most 16 characters.');
  // \p{M}: Hintçe, Arapça gibi dillerdeki birleşik işaretler (ör. Devanagari ünlü işaretleri) olmadan bu adlar reddediliyordu.
  if (!RegExp(r'^[\p{L}\p{M}\p{N} _.\-]+$', unicode: true).hasMatch(n)) {
    return t('Yalnızca harf, rakam, boşluk, nokta, tire ve alt çizgi kullanabilirsin.', 'Use only letters, numbers, spaces, dots, dashes and underscores.');
  }
  final flat = n.toLowerCase().replaceAll(RegExp(r'[^a-zçğıöşü0-9]'), '');
  const longBad = ['fuck', 'shit', 'bitch', 'nigg', 'orospu', 'yarrak', 'yarak', 'sikik', 'sikerim', 'amcik', 'amcık', 'götveren', 'piç', 'fasist', 'nazi', 'hitler'];
  const exactBad = ['amk', 'aq', 'sik', 'göt', 'oç', 'mk'];
  for (final w in longBad) {
    if (flat.contains(w)) return t('Bu ad kullanılamaz, başka bir ad seç.', 'This name is not allowed, please pick another.');
  }
  if (exactBad.contains(flat)) return t('Bu ad kullanılamaz, başka bir ad seç.', 'This name is not allowed, please pick another.');
  return null;
}

class NameField extends StatelessWidget {
  const NameField({super.key, required this.controller, required this.error, required this.onChanged, this.autofocus = false});
  final TextEditingController controller;
  final String? error;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c) => OutlineInputBorder(borderRadius: BorderRadius.circular(Corners.control), borderSide: BorderSide(color: c, width: 2));
    return TextField(
      controller: controller,
      autofocus: autofocus,
      maxLength: 16,
      textCapitalization: TextCapitalization.words,
      style: ts(18, 800, C.ink),
      onChanged: onChanged,
      decoration: InputDecoration(
        counterText: '',
        filled: true,
        fillColor: Colors.white,
        labelText: t('Adın', 'Your name'),
        labelStyle: Txt.body.copyWith(color: C.englishName),
        errorText: error,
        errorStyle: ts(13, 800, C.heartDark),
        contentPadding: const EdgeInsets.all(Space.lg),
        enabledBorder: b(C.line),
        focusedBorder: b(C.heartDark),
        errorBorder: b(C.heartDark),
        focusedErrorBorder: b(C.heartDark),
      ),
    );
  }
}

/// Adı sorar ya da değiştirir. Kaydedilirse true döner.
/// Var olan adı değiştirmek Pro özelliğidir; ilk ad seçimi herkese açıktır.
Future<bool> changeName(BuildContext context) async {
  if (Progress.i.name.isNotEmpty && !Progress.i.pro) {
    if (proHintsVisible) openPaywall(context);
    return false;
  }
  return askName(context);
}

Future<bool> askName(BuildContext context, {bool dismissible = true}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: dismissible,
    builder: (_) => _NameDialog(canCancel: dismissible),
  );
  return ok == true;
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.canCancel});
  final bool canCancel;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _c = TextEditingController(text: Progress.i.name);
  String? _err;
  bool _touched = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  bool get _valid => nameError(_c.text) == null;

  Future<void> _save() async {
    final e = nameError(_c.text);
    if (e != null) {
      setState(() {
        _touched = true;
        _err = e;
      });
      return;
    }
    await Progress.i.setName(_c.text);
    Cloud.sync();
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.canCancel,
      child: Dialog(
        backgroundColor: C.bg,
        insetPadding: const EdgeInsets.all(Space.xl),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corners.pill)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Pulsi(size: 76, mood: PulsiMood.cheer, animate: !MediaQuery.disableAnimationsOf(context)),
            const SizedBox(height: Space.sm),
            Text(t('Adın ne?', 'What is your name?'), style: Txt.h2),
            const SizedBox(height: 6),
            Text(t('Sıralamada bu adla görüneceksin.', 'This is the name shown on the leaderboard.'), style: Txt.bodySoft.copyWith(color: C.englishName), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            NameField(
              controller: _c,
              autofocus: true,
              error: _touched ? _err : null,
              onChanged: (v) => setState(() {
                _touched = v.isNotEmpty;
                _err = nameError(v);
              }),
            ),
            const SizedBox(height: 14),
            PuffButton(onTap: _valid ? _save : null, child: Text(t('KAYDET', 'SAVE'))),
            if (widget.canCancel)
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(t('VAZGEÇ', 'CANCEL'), style: ts(14, 900, C.inkSoft, 1, .8)),
              ),
          ]),
        ),
      ),
    );
  }
}
