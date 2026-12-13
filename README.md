# Romantic Project - vietqr_dart

Dart port of the [vietqr](https://github.com/vietqr/vietqr-node) npm package: VietQR (NAPAS 247) payment QR codes
generated offline, Quick Links, full bank information and bank app deeplinks, with the same API and result codes.

## Features

- Same API as the npm package: `VietQR`, `genQRCodeBase64`, `genQRCodeBase64V1`, `genQRText`, `genQuickLink`,
  `getTemplate`, `getBanks`, `generateQR`, `findBank`.
- QR text and plain QR images (PNG, JPG, SVG) are generated offline, in pure Dart (works on Flutter, server and web).
- Same input cleaning and result codes as `api.vietqr.io` (Vietnamese tones removed, upper-case account name, codes
  `11` to `25`).
- Bank information with names, codes, BIN, SWIFT and PNG/SVG/round logos, with an offline snapshot as a fallback.
- Deeplinks that open the bank app, with the transfer screen filled in for apps that support autofill.
- Reference data is generated from the upstream package and the VietQR services by a script, not copied by hand.

## Platform setup

None. The package does not use `dart:io` or any plugin.

Only `getBanks()` and `getBankApps()` make network requests. On Android add the internet permission to your app:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## Usage samples

Moving from Node: the Node result `res.data.data.qrDataURL` is `res.data!.qrDataURL` here.

```dart
import 'package:vietqr_dart/vietqr_dart.dart';

final vietQR = VietQR();

final res = await vietQR.genQRCodeBase64(
  bank: 'ICB', // BIN, bank code or short name
  accountName: 'QUY VAC XIN PHONG CHONG COVID',
  accountNumber: '113366668888',
  amount: '79000',
  memo: 'Ung Ho Quy Vac Xin',
  media: 'png', // 'png' | 'jpg' | 'svg'
);
if (res.isSuccess) {
  print(res.data!.qrCode); // QR text
  // res.data!.qrDataURL is a data: URL, for example for Image.memory:
  // base64Decode(res.data!.qrDataURL!.split(',').last)
} else {
  print('${res.code} ${res.desc}');
}
```

Bank information and app deeplink:

```dart
final bank = findBank('VietinBank')!;
print(bank.logoSvg);

final link = genDeepLink(
  bank: 'VietinBank',
  accountNumber: '113366668888',
  amount: 79000,
  memo: 'Ung Ho Quy Vac Xin',
  returnUrl: 'myapp://done', // needed for autofill
);
```

Template image link (drawn online by img.vietqr.io):

```dart
final url = vietQR.genQuickLink(
  bank: '970415',
  accountNumber: '113366668888',
  template: 'compact',
  media: '.jpg',
);
```

## Customization

`VietQR(...)`

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `client` | `http.Client?` | `null` | HTTP client used by `getBanks()` and `getBankApps()` |
| `apiUrl` | `String` | `https://api.vietqr.io` | Base URL of the bank list API |
| `timeout` | `Duration` | 2 seconds | Total time for a request before the offline list is returned |
| `clientID`, `apiKey` | `String` | `''` | Accepted for parity with the npm package, ignored |

`genQRCodeBase64(...)` and `genQRCodeBase64V1(...)` (`template` is named `format` in V1)

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `bank` | `String` | `''` | BIN, bank code or short name |
| `accountName` | `String` | `''` | Account holder, 5 to 50 letters after cleaning |
| `accountNumber` | `String` | `''` | Account number or alias, 3 to 25 letters and digits |
| `amount` | `Object` | `''` | Digits only, at most 13. `0` or empty means no amount |
| `memo` | `String` | `''` | Transfer note, at most 95 characters after cleaning |
| `template` | `String` | `'qr_only'` | `'text'` returns only the QR text, any other value gives a plain QR image |
| `media` | `String` | `'png'` | `'png'`, `'jpg'` or `'svg'` |

`genQuickLink(...)` takes the same fields, with `template` (see `getTemplate()`) and `media` (`'.png'` by default,
`'.jpg'` or `'.svg'`).

`genDeepLink(...)`

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `bank` | `String` | required | BIN, bank code, short name or app id |
| `accountNumber` | `String` | `''` | Receiving account |
| `amount` | `Object?` | `null` | Amount |
| `memo` | `String` | `''` | Cleaned to ASCII and cut to 40 characters |
| `accountName` | `String` | `''` | Receiving account name |
| `returnUrl` | `String?` | `null` | Link back to your app, needed for autofill |
| `from` | `String?` | `null` | Your app name shown by the service, 1 to 10 letters or digits |

Result codes of `generateQR`: `00` success, `01` empty input, `11` to `13` missing field, `21` to `24` invalid
field, `25` `addInfo` longer than 95 characters.

## Development environment

- Dart SDK `^3.5.0`.
- `dart run tool/sync.dart` regenerates `lib/src/data/*.g.dart` and `test/golden/upstream_fixtures.json` from the
  upstream package (pinned in `tool/upstream.json`) and the VietQR services. It needs `git`, `node` and `npm`.
  A weekly workflow runs it and opens a pull request when something changed.
- `dart test` compares the port with outputs recorded from the upstream package.
- `dart run tool/scan_check.dart` and `node tool/scan_check.js <upstream checkout>` decode the generated images with
  an independent QR reader.
