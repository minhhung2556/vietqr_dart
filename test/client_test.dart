import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:vietqr_dart/vietqr_dart.dart';

void main() {
  group('getBanks', () {
    test('returns the live list when the API answers', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), 'https://api.vietqr.io/v2/banks');
        return http.Response(
          jsonEncode({
            'code': '00',
            'desc': 'Get Bank list successful! Total 1 banks',
            'data': [
              {
                'id': 1,
                'name': 'Test bank',
                'code': 'TST',
                'bin': '999999',
                'shortName': 'Test',
                'logo': 'https://example.com/tst.png',
              },
            ],
          }),
          200,
        );
      });
      final result = await VietQR(client: client).getBanks();
      expect(result.data.single.bin, '999999');
    });

    test('falls back to the bundled list on a server error', () async {
      final client = MockClient((_) async => http.Response('oops', 500));
      final result = await VietQR(client: client).getBanks();
      expect(result.code, '00');
      expect(result.data.length, banks.length);
    });

    test('falls back to the bundled list on a timeout', () async {
      final client = MockClient(
        (_) => Future.delayed(
          const Duration(seconds: 1),
          () => http.Response('{}', 200),
        ),
      );
      final result = await VietQR(
        client: client,
        timeout: const Duration(milliseconds: 50),
      ).getBanks();
      expect(result.data.length, banks.length);
    });
  });

  group('getBankApps', () {
    test('falls back to the bundled apps when the service fails', () async {
      final client = MockClient((_) async => http.Response('oops', 503));
      final apps = await VietQR(client: client).getBankApps();
      expect(apps.length, bankApps.length);
    });

    test('filters by platform', () async {
      final client = MockClient((_) async => http.Response('oops', 503));
      final ios = await VietQR(client: client)
          .getBankApps(platform: BankAppPlatform.ios);
      expect(ios.every((a) => a.onIos), isTrue);
      expect(ios.length, lessThanOrEqualTo(bankApps.length));
    });
  });

  group('genQRCodeBase64', () {
    final sample = {
      'bank': '970415',
      'accountName': 'QUY VAC XIN PHONG CHONG COVID',
      'accountNumber': '113366668888',
      'amount': '79000',
      'memo': 'Ung Ho Quy Vac Xin',
    };

    test('returns a PNG data URL by default', () async {
      final res = await VietQR().genQRCodeBase64(
        bank: sample['bank']!,
        accountName: sample['accountName']!,
        accountNumber: sample['accountNumber']!,
        amount: sample['amount']!,
        memo: sample['memo']!,
      );
      expect(res.isSuccess, isTrue);
      expect(res.data!.qrDataURL, startsWith('data:image/png;base64,'));
      expect(res.data!.qrCode, startsWith('000201010212'));
    });

    test('supports jpg, svg and text', () async {
      final vietQR = VietQR();
      Future<GenerateResult> run({String media = 'png', String? t}) =>
          vietQR.genQRCodeBase64(
            bank: 'ICB',
            accountName: 'Nguyen Van A',
            accountNumber: '113366668888',
            media: media,
            template: t ?? 'qr_only',
          );
      expect(
        (await run(media: 'jpg')).data!.qrDataURL,
        startsWith('data:image/jpeg;base64,'),
      );
      expect(
        (await run(media: 'svg')).data!.qrDataURL,
        startsWith('data:image/svg+xml;base64,'),
      );
      expect((await run(t: 'text')).data!.qrDataURL, isNull);
    });

    test('V1 reads the template from format', () async {
      final res = await VietQR().genQRCodeBase64V1(
        bank: 'ICB',
        accountName: 'Nguyen Van A',
        accountNumber: '113366668888',
        format: 'text',
      );
      expect(res.data!.qrDataURL, isNull);
    });

    test('reports the API error codes', () async {
      final res = await VietQR().genQRCodeBase64(
        bank: 'ICB',
        accountName: 'Nguyen Van A',
        accountNumber: '12',
      );
      expect(res.code, '21');
      expect(res.data, isNull);
    });
  });
}
