import 'package:test/test.dart';
import 'package:vietqr_dart/src/payload.dart';

void main() {
  group('genQRText', () {
    // Payloads decoded from real api.vietqr.io images (same samples as the
    // vietqr npm package tests).
    test('matches the payload of vietinbank with amount and memo', () {
      expect(
        genQRText(
          acqId: '970415',
          accountNo: '113366668888',
          amount: 790000,
          addInfo: 'dong qop quy vac xin',
        ),
        '00020101021238560010A0000007270126000697041501121133666688880208QRIBFTTA530370454067900005802VN62240820dong qop quy vac xin6304528C',
      );
    });

    test('matches a static payload without amount', () {
      expect(
        genQRText(acqId: '970436', accountNo: '0011002299881'),
        '00020101021138570010A00000072701270006970436011300110022998810208QRIBFTTA53037045802VN63047B43',
      );
    });

    test('rejects an acqId that is not a 6-digit BIN', () {
      expect(
        () => genQRText(acqId: 'VCB', accountNo: '123'),
        throwsArgumentError,
      );
    });

    test('rejects a missing accountNo', () {
      expect(
        () => genQRText(acqId: '970436', accountNo: ''),
        throwsArgumentError,
      );
    });

    test('rejects non ASCII text and values over 99 characters', () {
      expect(
        () => genQRText(acqId: '970436', accountNo: '123', addInfo: 'đ'),
        throwsArgumentError,
      );
      expect(
        () => genQRText(
          acqId: '970436',
          accountNo: '123',
          addInfo: 'a' * 100,
        ),
        throwsRangeError,
      );
    });
  });

  test('crc16 matches the CCITT-FALSE check value', () {
    expect(crc16('123456789'), '29B1');
  });
}
