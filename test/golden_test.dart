// Compares this port with outputs recorded from the upstream vietqr npm
// package. The fixtures are rebuilt by `dart run tool/sync.dart`.
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:vietqr_dart/vietqr_dart.dart';

void main() {
  final fixtures = jsonDecode(
    File('test/golden/upstream_fixtures.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final golden = fixtures['golden'] as Map<String, dynamic>;

  group('generateQR matches upstream', () {
    for (final raw in golden['generate'] as List) {
      final c = raw as Map<String, dynamic>;
      final input = c['input'] as Map<String, dynamic>;
      final expected = c['output'] as Map<String, dynamic>;
      test(jsonEncode(input), () {
        final result = generateQR(
          accountNo: input['accountNo'],
          accountName: input['accountName'],
          acqId: input['acqId'],
          addInfo: input['addInfo'],
          amount: input['amount'],
          template: 'text',
        );
        expect(result.code, expected['code']);
        expect(result.desc, expected['desc']);
        final data = expected['data'] as Map<String, dynamic>?;
        if (data == null) {
          expect(result.data, isNull);
        } else {
          expect(result.data!.acqId, data['acqId']);
          expect(result.data!.accountName, data['accountName']);
          expect(result.data!.qrCode, data['qrCode']);
          expect(result.data!.qrDataURL, isNull);
        }
      });
    }
  });

  group('genQRText matches upstream', () {
    for (final raw in golden['genQRText'] as List) {
      final c = raw as Map<String, dynamic>;
      final input = c['input'] as Map<String, dynamic>;
      final expected = c['output'] as Map<String, dynamic>;
      test(jsonEncode(input), () {
        String build() => genQRText(
              acqId: input['acqId'],
              accountNo: input['accountNo'],
              amount: input['amount'],
              addInfo: input['addInfo'],
            );
        if (expected.containsKey('text')) {
          expect(build(), expected['text']);
        } else if (expected['error'] == 'RangeError') {
          expect(build, throwsRangeError);
        } else {
          expect(build, throwsArgumentError);
        }
      });
    }
  });

  group('genQuickLink matches upstream', () {
    final vietQR = VietQR();
    for (final raw in golden['quickLink'] as List) {
      final c = raw as Map<String, dynamic>;
      final input = c['input'] as Map<String, dynamic>;
      test(jsonEncode(input), () {
        expect(
          vietQR.genQuickLink(
            bank: input['bank'] as String? ?? '',
            accountName: input['accountName'] as String? ?? '',
            accountNumber: input['accountNumber'] as String? ?? '',
            amount: input['amount'] as String? ?? '',
            memo: input['memo'] as String? ?? '',
            template: input['template'] as String? ?? 'qr_only',
            media: input['media'] as String? ?? '',
          ),
          c['output'],
        );
      });
    }
  });

  group('findBank matches upstream', () {
    for (final raw in golden['findBank'] as List) {
      final c = raw as Map<String, dynamic>;
      test('${c['input']}', () {
        expect(findBank(c['input'])?.bin, c['output']);
      });
    }
  });

  test('getTemplate matches upstream', () async {
    final result = await VietQR().getTemplate();
    expect(result.code, '00');
    expect(result.desc, 'success');
    expect(result.data, isNotEmpty);
    expect(result.data.every((t) => t.demo.contains(t.template)), isTrue);
  });
}
