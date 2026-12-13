/// Plain QR code images (modules and quiet zone only).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:qr/qr.dart';

const int _border = 4; // quiet zone, in modules
const int _targetSize = 480; // approximate image width in pixels

class _QrBitmap {
  _QrBitmap(String payload) {
    final code = QrCode(
      payload: QrPayload.fromString(payload),
      errorCorrectLevel: QrErrorCorrectLevel.medium,
    );
    _image = QrImage(code);
    modules = _image.moduleCount + _border * 2;
    scale = (_targetSize / modules).round().clamp(1, 1 << 20);
    size = modules * scale;
  }

  late final QrImage _image;
  late final int modules;
  late final int scale;
  late final int size;

  /// Whether the module at ([x], [y]) in module units (quiet zone included)
  /// is dark.
  bool module(int x, int y) {
    final column = x - _border;
    final row = y - _border;
    if (row < 0 ||
        column < 0 ||
        row >= _image.moduleCount ||
        column >= _image.moduleCount) {
      return false;
    }
    return _image.isDark(row, column);
  }

  /// Whether the pixel at ([x], [y]) is dark.
  bool dark(int x, int y) => module(x ~/ scale, y ~/ scale);
}

String _toSvg(_QrBitmap qr) {
  final path = StringBuffer();
  for (var y = 0; y < qr.modules; y++) {
    var x = 0;
    while (x < qr.modules) {
      if (!qr.module(x, y)) {
        x++;
        continue;
      }
      final start = x;
      while (x < qr.modules && qr.module(x, y)) {
        x++;
      }
      path.write('M$start ${y}h${x - start}v1h-${x - start}z');
    }
  }
  return '<svg xmlns="http://www.w3.org/2000/svg" width="${qr.size}" '
      'height="${qr.size}" viewBox="0 0 ${qr.modules} ${qr.modules}" '
      'shape-rendering="crispEdges">'
      '<rect width="${qr.modules}" height="${qr.modules}" fill="#ffffff"/>'
      '<path fill="#000000" d="$path"/></svg>';
}

img.Image _toImage(_QrBitmap qr) {
  final image = img.Image(width: qr.size, height: qr.size, numChannels: 1);
  for (var y = 0; y < qr.size; y++) {
    for (var x = 0; x < qr.size; x++) {
      image.setPixelR(x, y, qr.dark(x, y) ? 0 : 255);
    }
  }
  return image;
}

/// Draws [payload] as a plain QR code and returns a `data:` URL.
///
/// [media] is `'png'` (default), `'jpg'` / `'jpeg'` or `'svg'`; a leading dot
/// is accepted. Unknown values give a PNG.
String qrDataUrl(String payload, [String? media]) {
  final type = (media == null || media.isEmpty ? 'png' : media)
      .replaceFirst(RegExp(r'^\.'), '')
      .toLowerCase();
  final qr = _QrBitmap(payload);
  if (type == 'svg') {
    return 'data:image/svg+xml;base64,'
        '${base64Encode(utf8.encode(_toSvg(qr)))}';
  }
  final image = _toImage(qr);
  if (type == 'jpg' || type == 'jpeg') {
    final bytes = Uint8List.fromList(img.encodeJpg(image, quality: 90));
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }
  final bytes = Uint8List.fromList(img.encodePng(image));
  return 'data:image/png;base64,${base64Encode(bytes)}';
}
