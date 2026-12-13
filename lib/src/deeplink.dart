/// Deeplinks that open a bank app, through the free dl.vietqr.io service.
library;

import 'banks.dart';
import 'text.dart';

/// Base URL of the VietQR deeplink service.
const String deeplinkBaseUrl = 'https://dl.vietqr.io';

final RegExp _fromPattern = RegExp(r'^[A-Za-z0-9]{1,10}$');

/// Builds a `https://dl.vietqr.io/pay` link for [bank] (a BIN, bank code,
/// short name or app id).
///
/// With only the bank, the link opens the bank app. With [accountNumber],
/// [amount] and [returnUrl], apps that support autofill open the transfer
/// screen already filled in. [memo] is cleaned to plain ASCII and cut to 40
/// characters, as the service requires. [from] is your app name shown by the
/// service, 1 to 10 letters or digits.
///
/// Throws [ArgumentError] when the bank has no app in the deeplink list or
/// [from] is not valid.
String genDeepLink({
  required String bank,
  String accountNumber = '',
  Object? amount,
  String memo = '',
  String accountName = '',
  String? returnUrl,
  String? from,
}) {
  final app = findBankApp(bank);
  if (app == null) {
    throw ArgumentError.value(
      bank,
      'bank',
      'no bank app with a deeplink for this bank',
    );
  }
  if (from != null && !_fromPattern.hasMatch(from)) {
    throw ArgumentError.value(
      from,
      'from',
      'must be 1 to 10 letters or digits',
    );
  }
  final code = (findBank(bank)?.code ?? app.appId).toLowerCase();
  final cleanedMemo = removeSpecialChars(removeVietnameseTones(memo)).trim();
  final shortMemo =
      cleanedMemo.length > 40 ? cleanedMemo.substring(0, 40) : cleanedMemo;
  final amountText = amount == null ? '' : amount.toString();

  final query = <String>['app=${Uri.encodeComponent(app.appId)}'];
  void add(String key, String value, {bool keepAt = false}) {
    if (value.isEmpty) return;
    var encoded = Uri.encodeComponent(value);
    if (keepAt) encoded = encoded.replaceAll('%40', '@');
    query.add('$key=$encoded');
  }

  if (accountNumber.isNotEmpty) add('ba', '$accountNumber@$code', keepAt: true);
  add('am', amountText);
  add('tn', shortMemo);
  add('bn', accountName);
  add('url', returnUrl ?? '');
  add('fr', from ?? '');
  return '$deeplinkBaseUrl/pay?${query.join('&')}';
}
