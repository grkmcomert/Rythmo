import 'l10n.dart';

/// Atlastaki tıbbi bilginin dayandığı kılavuzlar ve makaleler (App Store 1.4.1 atıf şartı).
/// Künyeler Crossref'ten doğrulandı; bağlantılar DOI üzerinden yayıncıya gider.
class Source {
  const Source(this.title, this.cite, this.doi);
  final String title, cite, doi;

  String get url => 'https://doi.org/$doi';

  /// Kılavuzun adındaki yıl (ör. "2018 ACC/AHA/HRS Guideline" için 2018); adında yıl yoksa künyedeki yayın yılı.
  String get year => (_yearRe.firstMatch(title) ?? _yearRe.firstMatch(cite))?.group(0) ?? '';
}

final _yearRe = RegExp(r'\b(?:19|20)\d{2}\b');

/// Atlas kartında etiket olarak gösterilen kısa adlar (kılavuz + yıl). Yıl [Source.year] ile uyumlu olmalı.
const kSourceShort = <String, String>{
  'ahaAls': 'AHA ALS 2025',
  'ercAls': 'ERC ALS 2025',
  'ecgStd': 'AHA/ACC/HRS EKG 2007',
  'ecgIvcd': 'AHA/ACCF/HRS EKG iletim 2009',
  'brady': 'ACC/AHA/HRS Bradikardi 2018',
  'svt': 'ACC/AHA/HRS Supraventricular Tachycardia 2015',
  'svtEsc': 'ESC Supraventricular Tachycardia 2019',
  'af': 'ACC/AHA Atrial Fibrillation 2023',
  'afEsc': 'ESC Atrial Fibrillation 2024',
  'va': 'AHA/ACC/HRS Ventriküler aritmi 2017',
  'vaEsc': 'ESC Ventriküler aritmi 2022',
  'tdp': 'AHA/ACCF Torsades 2010',
  'revert': 'REVERT 2015',
};

/// [kSourceShort]'un Türkçe dışındaki dillerde gösterilen karşılığı. Kılavuzların asıl adı İngilizce olduğu için
/// çevrilmez; Türkçe kelimeler (iletim, Bradikardi, Ventriküler aritmi) başka dilde görünmesin diye ayrı tutulur.
const kSourceShortEn = <String, String>{
  'ahaAls': 'AHA ALS 2025',
  'ercAls': 'ERC ALS 2025',
  'ecgStd': 'AHA/ACC/HRS ECG 2007',
  'ecgIvcd': 'AHA/ACCF/HRS ECG Conduction 2009',
  'brady': 'ACC/AHA/HRS Bradycardia 2018',
  'svt': 'ACC/AHA/HRS Supraventricular Tachycardia 2015',
  'svtEsc': 'ESC Supraventricular Tachycardia 2019',
  'af': 'ACC/AHA Atrial Fibrillation 2023',
  'afEsc': 'ESC Atrial Fibrillation 2024',
  'va': 'AHA/ACC/HRS Ventricular Arrhythmias 2017',
  'vaEsc': 'ESC Ventricular Arrhythmias 2022',
  'tdp': 'AHA/ACCF Torsades 2010',
  'revert': 'REVERT 2015',
};

/// Kaynağın kısa adı, uygulama diline göre.
String? sourceShort(String key) => (Lang.i.code == 'tr' ? kSourceShort : kSourceShortEn)[key];

const kSources = <String, Source>{
  'ahaAls': Source(
    'Part 9: Adult Advanced Life Support. 2025 AHA Guidelines for CPR and ECC',
    'Wigginton JG, et al. Circulation. 2025;152(Suppl 2).',
    '10.1161/CIR.0000000000001376',
  ),
  'ercAls': Source(
    'European Resuscitation Council Guidelines 2025: Adult Advanced Life Support',
    'Soar J, et al. Resuscitation. 2025;215(Suppl 1):110769.',
    '10.1016/j.resuscitation.2025.110769',
  ),
  'ecgStd': Source(
    'Recommendations for the Standardization and Interpretation of the Electrocardiogram (AHA/ACC/HRS, Part I)',
    'Kligfield P, et al. Circulation. 2007;115:1306-1324.',
    '10.1161/CIRCULATIONAHA.106.180200',
  ),
  'ecgIvcd': Source(
    'AHA/ACCF/HRS Recommendations for the Standardization and Interpretation of the ECG, Part III: Intraventricular Conduction Disturbances',
    'Surawicz B, et al. Circulation. 2009;119:e235-e240.',
    '10.1161/CIRCULATIONAHA.108.191095',
  ),
  'brady': Source(
    '2018 ACC/AHA/HRS Guideline on the Evaluation and Management of Patients With Bradycardia and Cardiac Conduction Delay',
    'Kusumoto FM, et al. Circulation. 2019;140:e382-e482.',
    '10.1161/CIR.0000000000000628',
  ),
  'svt': Source(
    '2015 ACC/AHA/HRS Guideline for the Management of Adult Patients With Supraventricular Tachycardia',
    'Page RL, et al. Circulation. 2016;133:e506-e574.',
    '10.1161/CIR.0000000000000311',
  ),
  'svtEsc': Source(
    '2019 ESC Guidelines for the management of patients with supraventricular tachycardia',
    'Brugada J, et al. Eur Heart J. 2020;41:655-720.',
    '10.1093/eurheartj/ehz467',
  ),
  'af': Source(
    '2023 ACC/AHA/ACCP/HRS Guideline for the Diagnosis and Management of Atrial Fibrillation',
    'Joglar JA, et al. Circulation. 2024;149:e1-e156.',
    '10.1161/CIR.0000000000001193',
  ),
  'afEsc': Source(
    '2024 ESC Guidelines for the management of atrial fibrillation',
    'Van Gelder IC, et al. Eur Heart J. 2024;45:3314-3414.',
    '10.1093/eurheartj/ehae176',
  ),
  'va': Source(
    '2017 AHA/ACC/HRS Guideline for Management of Patients With Ventricular Arrhythmias and the Prevention of Sudden Cardiac Death',
    'Al-Khatib SM, et al. Circulation. 2018;138:e272-e391.',
    '10.1161/CIR.0000000000000549',
  ),
  'vaEsc': Source(
    '2022 ESC Guidelines for the management of patients with ventricular arrhythmias and the prevention of sudden cardiac death',
    'Zeppenfeld K, et al. Eur Heart J. 2022;43:3997-4126.',
    '10.1093/eurheartj/ehac262',
  ),
  'tdp': Source(
    'Prevention of Torsade de Pointes in Hospital Settings (AHA/ACCF Scientific Statement)',
    'Drew BJ, et al. Circulation. 2010;121:1047-1060.',
    '10.1161/CIRCULATIONAHA.109.192704',
  ),
  'revert': Source(
    'Postural modification to the standard Valsalva manoeuvre for emergency treatment of supraventricular tachycardias (REVERT)',
    'Appelboam A, et al. Lancet. 2015;386:1747-1753.',
    '10.1016/S0140-6736(15)61485-4',
  ),
};

/// Her ritmin kartında gösterilen kaynaklar. ECG ölçütleri her kartta, tedavi kılavuzları ritme göre.
const kRhythmSources = <String, List<String>>{
  'nsr': ['ecgStd', 'ahaAls'],
  'sinBrady': ['ecgStd', 'brady', 'ahaAls', 'ercAls'],
  'sinTachy': ['ecgStd', 'svt', 'ahaAls'],
  'sinArr': ['ecgStd', 'brady'],
  'pac': ['ecgStd', 'svtEsc'],
  'mat': ['ecgStd', 'svt', 'svtEsc'],
  'af': ['ecgStd', 'af', 'afEsc', 'ahaAls'],
  'flutter': ['ecgStd', 'af', 'svt', 'ahaAls'],
  'svt': ['ecgStd', 'svt', 'svtEsc', 'revert', 'ahaAls'],
  'junctional': ['ecgStd', 'brady', 'ahaAls'],
  'pvc': ['ecgStd', 'ecgIvcd', 'va', 'vaEsc'],
  'bigeminy': ['ecgStd', 'ecgIvcd', 'va', 'vaEsc'],
  'idio': ['ecgStd', 'ecgIvcd', 'vaEsc', 'ahaAls'],
  'vt': ['ecgStd', 'ecgIvcd', 'ahaAls', 'va', 'vaEsc'],
  'torsades': ['ecgStd', 'tdp', 'ahaAls', 'va'],
  'vf': ['ahaAls', 'ercAls', 'va'],
  'asystole': ['ahaAls', 'ercAls'],
  'pea': ['ahaAls', 'ercAls'],
  'av1': ['ecgStd', 'brady'],
  'mobitz1': ['ecgStd', 'brady', 'ahaAls'],
  'mobitz2': ['ecgStd', 'brady', 'ahaAls'],
  'av3': ['ecgStd', 'brady', 'ahaAls'],
  'paced': ['ecgStd', 'brady', 'ahaAls'],
  'sinPause': ['ecgStd', 'brady', 'ahaAls'],
  'wap': ['ecgStd', 'svt', 'svtEsc'],
  'at': ['ecgStd', 'svt', 'svtEsc', 'ahaAls'],
  'pjc': ['ecgStd', 'brady'],
  'accJunc': ['ecgStd', 'brady', 'ahaAls'],
  'trigeminy': ['ecgStd', 'ecgIvcd', 'va', 'vaEsc'],
  'nsvt': ['ecgStd', 'ecgIvcd', 'va', 'vaEsc'],
  'aivr': ['ecgStd', 'ecgIvcd', 'va', 'vaEsc'],
  'polyVT': ['ecgStd', 'ecgIvcd', 'ahaAls', 'va', 'vaEsc'],
  'agonal': ['ahaAls', 'ercAls'],
  'av2to1': ['ecgStd', 'brady', 'ahaAls'],
};

List<Source> sourcesFor(String rhythmId) => [for (final k in kRhythmSources[rhythmId] ?? const ['ecgStd', 'ahaAls']) kSources[k]!];

/// Ritim ölçütleri (hız, düzen, P, PR, QRS) ve ayırt etme ipuçları için dayanak kaynakları.
/// EKG standardı yoksa (VF, asistoli, PEA gibi) ritmin tanımı kılavuzdan gelir ve tüm kaynaklar döner.
List<String> criteriaKeysFor(String rhythmId) {
  final all = kRhythmSources[rhythmId] ?? const ['ecgStd', 'ahaAls'];
  final ecg = [for (final k in all) if (k == 'ecgStd' || k == 'ecgIvcd') k];
  return ecg.isEmpty ? all : ecg;
}

/// "Sahada ne yapılır?" bilgisinin dayandığı tedavi kılavuzları (EKG standartları hariç).
List<String> managementKeysFor(String rhythmId) {
  final all = kRhythmSources[rhythmId] ?? const ['ecgStd', 'ahaAls'];
  final rest = [for (final k in all) if (k != 'ecgStd' && k != 'ecgIvcd') k];
  return rest.isEmpty ? all : rest;
}

/// Şok ve kardiyoversiyon bilgisinin dayandığı resüsitasyon kılavuzları.
List<String> shockKeysFor(String rhythmId) => [for (final k in managementKeysFor(rhythmId)) if (k == 'ahaAls' || k == 'ercAls') k];

/// Anahtar listesinin tek satırlık okunur hâli: "AHA ALS 2025 · ACC/AHA/HRS Bradikardi 2018".
String shortLine(List<String> keys) => [for (final k in keys) sourceShort(k) ?? kSources[k]?.title ?? k].join(' · ');
