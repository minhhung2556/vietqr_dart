/// Text cleaning used before building a QR payload.
library;

import 'data/diacritics.g.dart';

/// Removes Vietnamese (and other Latin) diacritics, with the same result as
/// `normalize('NFD')` followed by dropping the combining marks.
String removeVietnameseTones(String value) {
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    if (rune >= 0x0300 && rune <= 0x036f) continue;
    if (rune == 0x111) {
      buffer.write('d');
    } else if (rune == 0x110) {
      buffer.write('D');
    } else {
      buffer.write(diacritics[rune] ?? String.fromCharCode(rune));
    }
  }
  return buffer.toString();
}

/// Drops everything except ASCII letters, digits and spaces, and squeezes
/// repeated spaces.
String removeSpecialChars(String value) => value
    .replaceAll(RegExp(r'[^a-zA-Z0-9 ]'), '')
    .replaceAll(RegExp(r'\s\s+'), ' ');
