import 'package:flutter/material.dart';
import 'config.dart';
import 'l10n.dart';
import 'screens_pro.dart' show openLink;
import 'theme.dart';
import 'usage.dart';

/// Avrupa'daki kullanıcıya bir kez sorulur. İki düğme aynı boydadır: onay kuralları reddetmenin de
/// kabul etmek kadar kolay olmasını ister.
Future<void> askUsage(BuildContext context) async {
  if (!Usage.i.shouldAsk) return;
  final yes = await showDialog<bool>(context: context, barrierDismissible: false, builder: (_) => const UsageDialog());
  if (yes != null) await Usage.i.choose(yes);
}

class UsageDialog extends StatelessWidget {
  const UsageDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Sticker('m_doctor', size: 110),
          const SizedBox(height: 8),
          Text(t('Rhythmo’yu birlikte geliştirelim mi?', 'Help us improve Rhythmo?'), style: Txt.h3, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            t('Hangi dersleri bitirdiğini ve hangi ekranları açtığını bilirsek uygulamayı daha iyi hale getirebiliriz. Bunun için Google Analytics kullanıyoruz. Adını ve sorulara verdiğin cevapları göndermiyoruz. Kararını istediğin zaman Profil’den değiştirebilirsin.',
                'Knowing which lessons you finish and which screens you open helps us make the app better. We use Google Analytics for this. We never send your name or your answers. You can change your mind anytime in Profile.'),
            style: Txt.bodySoft,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          PuffButton(color: C.mint, shadow: C.mintDark, onTap: () => Navigator.of(context).pop(true), child: Text(t('İZİN VER', 'ALLOW'))),
          const SizedBox(height: 10),
          PuffButton(color: C.grape, shadow: C.grapeDark, onTap: () => Navigator.of(context).pop(false), child: Text(t('İZİN VERME', 'DON’T ALLOW'))),
          if (Cfg.privacyUrl.isNotEmpty)
            TextButton(onPressed: () => openLink(Cfg.privacyUrl), child: Text(t('Gizlilik Politikası', 'Privacy Policy'), style: ts(14, 800, C.inkSoft))),
        ]),
      ),
    );
  }
}
