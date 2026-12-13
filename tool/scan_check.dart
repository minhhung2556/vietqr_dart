// Writes sample QR images from this package to build/scan so that
// tool/scan_check.js can decode them with an independent QR reader.
import 'dart:convert';
import 'dart:io';

import 'package:vietqr_dart/vietqr_dart.dart';

void main() {
  final dir = Directory('build/scan')..createSync(recursive: true);
  final cases = [
    (
      bank: 'ICB',
      account: '113366668888',
      amount: 79000,
      memo: 'Ung Ho Quy Vac Xin'
    ),
    (bank: 'vcb', account: '0011002299881', amount: 0, memo: ''),
    (bank: 'mbbank', account: '0123456789', amount: 100000, memo: 'x' * 95),
    (
      bank: 'tcb',
      account: 'ALIAS01',
      amount: 9999999999999,
      memo: 'cafe sua da'
    ),
  ];
  var index = 0;
  for (final c in cases) {
    for (final media in ['png', 'jpg']) {
      final result = generateQR(
        accountNo: c.account,
        accountName: 'Nguyen Van A',
        acqId: c.bank,
        addInfo: c.memo,
        amount: c.amount,
        media: media,
      );
      final data = result.data!;
      final bytes = base64Decode(data.qrDataURL!.split(',')[1]);
      File('${dir.path}/$index.$media').writeAsBytesSync(bytes);
      File('${dir.path}/$index.$media.txt').writeAsStringSync(data.qrCode);
      index++;
    }
  }
  stdout.writeln('wrote $index images to ${dir.path}');
}
