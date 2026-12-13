import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:test/test.dart';
import 'package:vietqr_dart/vietqr_dart.dart';

Uint8List _bytes(String dataUrl) =>
    base64Decode(dataUrl.substring(dataUrl.indexOf(',') + 1));

GenerateResult _make(String media) => generateQR(
      accountNo: '113366668888',
      accountName: 'Nguyen Van A',
      acqId: '970415',
      amount: 79000,
      media: media,
    );

void main() {
  test('PNG is a square image with a white quiet zone', () {
    final url = _make('png').data!.qrDataURL!;
    expect(url, startsWith('data:image/png;base64,'));
    final image = img.decodePng(_bytes(url))!;
    expect(image.width, image.height);
    expect(image.width, inInclusiveRange(400, 520));
    expect(image.getPixel(0, 0).r, 255);
    expect(image.getPixel(image.width - 1, image.height - 1).r, 255);
  });

  test('JPEG has the JPEG signature', () {
    final url = _make('.jpg').data!.qrDataURL!;
    expect(url, startsWith('data:image/jpeg;base64,'));
    final bytes = _bytes(url);
    expect(bytes.sublist(0, 2), [0xff, 0xd8]);
    expect(img.decodeJpg(bytes), isNotNull);
  });

  test('SVG is well formed and square', () {
    final url = _make('svg').data!.qrDataURL!;
    expect(url, startsWith('data:image/svg+xml;base64,'));
    final svg = utf8.decode(_bytes(url));
    expect(svg, startsWith('<svg xmlns="http://www.w3.org/2000/svg"'));
    expect(svg, contains('viewBox="0 0 '));
    expect(svg, endsWith('</svg>'));
  });

  test('an unknown media type gives a PNG', () {
    expect(
      _make('gif').data!.qrDataURL,
      startsWith('data:image/png;base64,'),
    );
  });
}
