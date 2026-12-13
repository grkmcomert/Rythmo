/// Locale assets checked against the expanded course catalog.
const kExpandedLocaleCodes = {
  'ar',
  'de',
  'es',
  'fr',
  'hi',
  'id',
  'it',
  'ja',
  'ko',
  'nl',
  'pl',
  'pt-BR',
  'ru',
  'sv',
  'zh-Hans',
  'zh-Hant',
};

/// Drafts use the same source schema without joining the release language list.
const kDraftCatalogCodes = {
  'bn', 'ca', 'cs', 'da', 'el', 'fi', 'he', 'hr', 'hu', 'ms',
  'nb', 'pt-PT', 'ro', 'sk', 'sl', 'th', 'uk', 'ur', 'vi',
};

bool usesExpandedCatalog(String code) =>
    kExpandedLocaleCodes.contains(code) || kDraftCatalogCodes.contains(code);
