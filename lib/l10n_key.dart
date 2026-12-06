/// The shared FNV-1a key used by the app and the translation tools.
String keyOf(String english) {
  var hash = 0x811c9dc5;
  for (final unit in english.codeUnits) {
    hash ^= unit;
    // Split the FNV prime so both products are exact in JavaScript numbers.
    hash = (hash * 0x193 + (hash & 0xff) * 0x01000000) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
