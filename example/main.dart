// Run with: dart run example/main.dart
import 'package:vietqr_dart/vietqr_dart.dart';

Future<void> main() async {
  final vietQR = VietQR();

  // Plain QR image and QR text, generated offline.
  final result = await vietQR.genQRCodeBase64(
    bank: '970415', // BIN, bank code ('ICB') or short name ('VietinBank')
    accountName: 'QUY VAC XIN PHONG CHONG COVID',
    accountNumber: '113366668888',
    amount: '79000',
    memo: 'Ung Ho Quy Vac Xin',
  );
  print('${result.code} ${result.desc}');
  print(result.data!.qrCode);
  print('${result.data!.qrDataURL!.substring(0, 40)}...');

  // Link to a template image drawn by img.vietqr.io.
  print(vietQR.genQuickLink(
    bank: '970415',
    accountNumber: '113366668888',
    amount: '79000',
    memo: 'Ung Ho Quy Vac Xin',
    template: 'compact',
  ));

  // Bank information, with logos.
  final bank = findBank('VietinBank')!;
  print('${bank.shortName} ${bank.bin} ${bank.logoSvg}');

  // Deeplink that opens the bank app with the transfer filled in.
  print(genDeepLink(
    bank: 'VietinBank',
    accountNumber: '113366668888',
    amount: 79000,
    memo: 'Ung Ho Quy Vac Xin',
    returnUrl: 'myapp://done',
  ));
}
