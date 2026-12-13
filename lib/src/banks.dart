/// Bank list lookup.
library;

import 'data/banks.g.dart' as data;
import 'data/bank_apps.g.dart' as apps;
import 'models.dart';

/// Banks bundled with the package (a snapshot of the VietQR bank list, used
/// to resolve bank codes offline and as the `getBanks` fallback).
const List<Bank> banks = data.banks;

/// Bank apps bundled with the package (a snapshot of the VietQR deeplink
/// service).
const List<BankApp> bankApps = apps.bankApps;

String _normalize(String value) =>
    value.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');

final Map<String, Bank> _byKey = () {
  final map = <String, Bank>{};
  for (final bank in banks) {
    for (final key in [bank.bin, bank.code, bank.shortName]) {
      map[_normalize(key)] = bank;
    }
  }
  return map;
}();

/// Finds a bank by BIN, code or short name. Case, spaces, `-` and `_` are
/// ignored, so `'970415'`, `'ICB'` and `'viet-tin bank'` style variants work.
/// Returns `null` when nothing matches.
Bank? findBank(Object? id) {
  if (id == null || id == '') return null;
  return _byKey[_normalize(id.toString())];
}

/// Finds the bank app for [bank], which can be anything `findBank` accepts or
/// an app id. Returns `null` when the bank has no app in the deeplink list.
BankApp? findBankApp(Object? bank) {
  if (bank == null || bank == '') return null;
  final key = _normalize(bank.toString());
  for (final app in bankApps) {
    if (_normalize(app.appId) == key) return app;
  }
  final found = findBank(bank);
  if (found == null) return null;
  final code = _normalize(found.code);
  for (final app in bankApps) {
    if (_normalize(app.appId) == code) return app;
  }
  return null;
}
