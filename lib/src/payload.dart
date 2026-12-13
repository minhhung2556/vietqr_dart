/// Builds the EMVCo / NAPAS 247 VietQR payload string.
library;

/// EMVCo data objects carry a 2-digit length, so a value is at most 99
/// characters long.
const int maxValueLength = 99;

/// Field 62 wraps the description in sub-field 08 (4 characters of header),
/// which leaves 95 characters for the text itself.
const int maxAddInfoLength = maxValueLength - 4;

final RegExp _printableAscii = RegExp(r'^[\x20-\x7e]*$');
final RegExp _bin = RegExp(r'^\d{6}$');

String _leaf(String id, String content) {
  if (content.length > maxValueLength) {
    throw RangeError(
      '[vietqr] field $id is ${content.length} characters long, '
      'the maximum is $maxValueLength',
    );
  }
  if (!_printableAscii.hasMatch(content)) {
    throw ArgumentError(
      '[vietqr] field $id must only contain printable ASCII characters',
    );
  }
  return '$id${content.length.toString().padLeft(2, '0')}$content';
}

final List<int> _crcTable = () {
  final table = <int>[];
  for (var n = 0; n < 256; n++) {
    var crc = 0;
    var c = n << 8;
    for (var i = 0; i < 8; i++) {
      crc = ((crc ^ c) & 0x8000) != 0 ? ((crc << 1) ^ 0x1021) : (crc << 1);
      c <<= 1;
    }
    table.add(crc & 0xffff);
  }
  return table;
}();

/// CRC-16/CCITT-FALSE of [input], as 4 upper-case hexadecimal digits.
String crc16(String input) {
  var crc = 0xffff;
  for (var i = 0; i < input.length; i++) {
    crc = ((crc << 8) ^ _crcTable[((crc >> 8) ^ input.codeUnitAt(i)) & 0xff]) &
        0xffff;
  }
  return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
}

/// Whether [value] counts as set, with the same rules as a JavaScript
/// truthiness check: `null`, `''`, `0`, `0.0` and `false` mean "not set".
bool isTruthy(Object? value) {
  if (value == null || value == false) return false;
  if (value is String) return value.isNotEmpty;
  if (value is num) return value != 0 && !value.isNaN;
  return true;
}

/// Converts [value] to text the way `String(value)` does in JavaScript for
/// the values this library accepts (integral doubles lose the `.0`).
String stringify(Object? value) {
  if (value == null) return '';
  if (value is double && value.isFinite && value == value.truncateToDouble()) {
    return value.toInt().toString();
  }
  return value.toString();
}

/// Low-level builder: values are written as given.
///
/// Throws instead of returning a QR text that no banking app can read:
/// [ArgumentError] when [acqId] is not a 6-digit BIN, [accountNo] is missing
/// or a value is not printable ASCII, and [RangeError] when a value is longer
/// than 99 characters. Use `generateQR` for cleaned input (Vietnamese tones
/// removed, bank code resolved to its BIN).
String genQRText({
  required Object? acqId,
  required Object? accountNo,
  Object? amount,
  Object? addInfo,
}) {
  final bin = stringify(acqId);
  if (!_bin.hasMatch(bin)) {
    throw ArgumentError(
      '[vietqr] acqId must be a 6-digit BIN, '
      'use findBank(code).bin to look it up',
    );
  }
  final account = stringify(accountNo);
  if (account.isEmpty) {
    throw ArgumentError('[vietqr] accountNo is required');
  }
  final buffer = StringBuffer()
    ..write(_leaf('00', '01'))
    ..write(_leaf('01', isTruthy(amount) ? '12' : '11'))
    ..write(
      _leaf(
        '38',
        _leaf('00', 'A000000727') +
            _leaf('01', _leaf('00', bin) + _leaf('01', account)) +
            _leaf('02', 'QRIBFTTA'),
      ),
    )
    ..write(_leaf('53', '704'));
  if (isTruthy(amount)) buffer.write(_leaf('54', stringify(amount)));
  buffer.write(_leaf('58', 'VN'));
  if (isTruthy(addInfo)) {
    buffer.write(_leaf('62', _leaf('08', stringify(addInfo))));
  }
  buffer.write('6304');
  final content = buffer.toString();
  return content + crc16(content);
}
