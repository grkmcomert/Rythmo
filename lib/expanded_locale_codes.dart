/// Locale assets checked against the expanded course catalog.
const kExpandedLocaleCodes = {
  'ar',
  'bn',
  'ca',
  'cs',
  'da',
  'de',
  'el',
  'es',
  'fi',
  'fr',
  'he',
  'hi',
  'hr',
  'hu',
  'id',
  'it',
  'ja',
  'ko',
  'ms',
  'nb',
  'nl',
  'pl',
  'pt-BR',
  'pt-PT',
  'ro',
  'ru',
  'sk',
  'sl',
  'sv',
  'th',
  'uk',
  'ur',
  'vi',
  'zh-Hans',
  'zh-Hant',
};

/// Drafts use the same source schema without joining the release language list.
const kDraftCatalogCodes = <String>{};

bool usesExpandedCatalog(String code) =>
    kExpandedLocaleCodes.contains(code) || kDraftCatalogCodes.contains(code);
