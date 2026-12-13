/// Dart port of the vietqr npm package: VietQR (NAPAS 247) payment QR codes,
/// Quick Links, bank information and bank app deeplinks.
library;

export 'src/banks.dart' show banks, bankApps, findBank, findBankApp;
export 'src/data/templates.g.dart' show templates;
export 'src/deeplink.dart' show deeplinkBaseUrl, genDeepLink;
export 'src/generate.dart' show generateQR;
export 'src/models.dart';
export 'src/payload.dart' show crc16, genQRText, maxAddInfoLength;
export 'src/vietqr.dart' show BankAppPlatform, VietQR;
