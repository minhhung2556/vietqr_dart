/// Offline replacement for `POST https://api.vietqr.io/v2/generate`.
///
/// Validation, codes and messages follow the API response so callers see the
/// same body. Only plain QR images are drawn offline; template images are
/// served by img.vietqr.io (see `genQuickLink`).
library;

import 'banks.dart';
import 'image.dart';
import 'models.dart';
import 'payload.dart';
import 'text.dart';

const Map<String, List<String>> _errors = {
  'MISSING_ALL_PARAM': ['01', 'Thông tin truyền lên không đúng.'],
  'MISSING_ACCOUNTNO': ['11', 'Missing accountNo!'],
  'MISSING_ACQID': ['12', 'Missing ACQID!'],
  'MISSING_ACCOUNTNAME': ['13', 'Missing accountName!'],
  'INVALID_ACCOUNTNO': [
    '21',
    'Invalid accountNo - số tài khoản thụ hưởng nhập số hoặc chữ(alias, '
        'nickname), tối thiểu 4 ký tự, tối đa 25 kí tự',
  ],
  'INVALID_ACQID': [
    '22',
    'Invalid acqId - Mã định danh ngân hàng (thường gọi là BIN) 6 chữ số, '
        'quy đinh bởi ngân hàng nước. Xem BIN tại '
        'https://api.vietqr.io/v2/banks ',
  ],
  'INVALID_ACCOUNTNAME': [
    '23',
    'Invalid accountName - Tên tài khoản là tiếng Việt không dấu, viết hoa, '
        'tối thiểu 5 ký tự, tối đa 50 kí tự, không chứa các ký tự đặc biệt.',
  ],
  'INVALID_AMOUNT': [
    '24',
    'Invalid amount - Trường chỉ nhập số, tối đa 13 kí tự',
  ],
  // Not an api.vietqr.io code: the API accepts a longer addInfo and answers
  // "00" with a QR text whose field 62 has a 3-digit length, which banking
  // apps cannot read.
  'INVALID_ADDINFO': [
    '25',
    'Invalid addInfo - Nội dung chuyển khoản tối đa $maxAddInfoLength kí tự '
        'sau khi bỏ dấu và kí tự đặc biệt',
  ],
};

GenerateResult _fail(String key) {
  final error = _errors[key]!;
  return GenerateResult(code: error[0], desc: error[1]);
}

bool _isEmpty(Object? value) => value == null || value == '';

final RegExp _accountNoPattern = RegExp(r'^[A-Za-z0-9]{3,25}$');
final RegExp _binPattern = RegExp(r'^\d{6}$');
final RegExp _accountNamePattern = RegExp(r'^[A-Z ]{5,50}$');
final RegExp _amountPattern = RegExp(r'^\d{1,13}$');

/// Generates the QR text and, unless [template] is `'text'`, a plain QR image.
///
/// [media] is `'png'` (default), `'jpg'` or `'svg'`. A [template] other than
/// `'qr_only'` or `'text'` still gives a plain QR image, since template
/// images are drawn by img.vietqr.io (use `genQuickLink`).
GenerateResult generateQR({
  Object? accountNo,
  Object? accountName,
  Object? acqId,
  Object? addInfo,
  Object? amount,
  String? template,
  String? media,
}) {
  if (accountNo == null &&
      accountName == null &&
      acqId == null &&
      addInfo == null &&
      amount == null &&
      template == null &&
      media == null) {
    return _fail('MISSING_ALL_PARAM');
  }

  final account = _isEmpty(accountNo) ? '' : stringify(accountNo);
  if (account.isEmpty) return _fail('MISSING_ACCOUNTNO');
  if (!_accountNoPattern.hasMatch(account)) return _fail('INVALID_ACCOUNTNO');

  // The API only takes a 6-digit BIN; offline we also accept a bank code or
  // short name (for example "ICB").
  var bin = _isEmpty(acqId) ? '' : stringify(acqId).trim();
  if (bin.isEmpty) return _fail('MISSING_ACQID');
  final bank = findBank(bin);
  if (!_binPattern.hasMatch(bin) && bank != null) bin = bank.bin;
  if (!_binPattern.hasMatch(bin)) return _fail('INVALID_ACQID');

  if (_isEmpty(accountName)) return _fail('MISSING_ACCOUNTNAME');
  final name = removeSpecialChars(removeVietnameseTones(stringify(accountName)))
      .toUpperCase()
      .replaceAll(RegExp(r'\d'), '')
      .trim();
  if (!_accountNamePattern.hasMatch(name)) return _fail('INVALID_ACCOUNTNAME');

  final info = _isEmpty(addInfo)
      ? ''
      : removeSpecialChars(removeVietnameseTones(stringify(addInfo))).trim();
  if (info.length > maxAddInfoLength) return _fail('INVALID_ADDINFO');

  // Same truthiness as the API: number 0 means "no amount", any other value
  // must be digits.
  final money = isTruthy(amount) ? stringify(amount) : '';
  if (money.isNotEmpty && !_amountPattern.hasMatch(money)) {
    return _fail('INVALID_AMOUNT');
  }

  final qrCode = genQRText(
    acqId: bin,
    accountNo: account,
    amount: money,
    addInfo: info,
  );

  final kind = (template == null || template.isEmpty) ? 'qr_only' : template;
  final String? dataUrl = kind == 'text' ? null : qrDataUrl(qrCode, media);
  return GenerateResult(
    code: '00',
    desc: 'Gen VietQR successful!',
    data: QrData(
      acqId: bin,
      accountName: name,
      qrCode: qrCode,
      qrDataURL: dataUrl,
    ),
  );
}
