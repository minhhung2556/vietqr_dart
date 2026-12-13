import 'package:test/test.dart';
import 'package:vietqr_dart/vietqr_dart.dart';

void main() {
  group('genDeepLink', () {
    test('only opens the app when no account is given', () {
      expect(
        genDeepLink(bank: 'MB'),
        'https://dl.vietqr.io/pay?app=mb',
      );
    });

    test('fills account, amount, memo and return url', () {
      final link = genDeepLink(
        bank: 'vietinbank',
        accountNumber: '113366668888',
        amount: 79000,
        memo: 'Ủng hộ quỹ',
        accountName: 'QUY VAC XIN',
        returnUrl: 'myapp://done',
        from: 'Shop1',
      );
      expect(
        link,
        'https://dl.vietqr.io/pay?app=icb&ba=113366668888@icb&am=79000'
        '&tn=Ung%20ho%20quy&bn=QUY%20VAC%20XIN&url=myapp%3A%2F%2Fdone&fr=Shop1',
      );
    });

    test('accepts a BIN and cuts the memo to 40 characters', () {
      final link = genDeepLink(
        bank: '970436',
        accountNumber: '0011002299881',
        memo: 'a' * 60,
      );
      expect(link, contains('app=vcb'));
      expect(link, contains('tn=${'a' * 40}'));
      expect(link, isNot(contains('a' * 41)));
    });

    test('rejects an unknown bank and a bad from value', () {
      expect(() => genDeepLink(bank: 'nope'), throwsArgumentError);
      expect(
        () => genDeepLink(bank: 'mb', from: 'too long name!'),
        throwsArgumentError,
      );
    });

    test('VietQR.genDeepLink gives the same link', () {
      expect(
        VietQR().genDeepLink(bank: 'mb', accountNumber: '123456', amount: 1),
        genDeepLink(bank: 'mb', accountNumber: '123456', amount: 1),
      );
    });
  });

  group('bank data', () {
    test('every bank has a BIN, code and name', () {
      expect(banks, isNotEmpty);
      for (final bank in banks) {
        expect(bank.bin, matches(RegExp(r'^\d{6}$')), reason: bank.code);
        expect(bank.code, isNotEmpty);
        expect(bank.name, isNotEmpty);
        expect(bank.logo, startsWith('https://'), reason: bank.code);
      }
    });

    test('findBankApp resolves a bank code, BIN and app id', () {
      expect(findBankApp('ICB')?.appId, 'icb');
      expect(findBankApp('970415')?.appId, 'icb');
      expect(findBankApp('icb')?.appName, contains('VietinBank'));
      expect(findBankApp('unknown'), isNull);
    });

    test('bank apps carry a logo for the platform they are listed on', () {
      for (final app in bankApps) {
        expect(app.onAndroid || app.onIos, isTrue, reason: app.appId);
        expect(app.logo, startsWith('https://'));
      }
    });
  });
}
