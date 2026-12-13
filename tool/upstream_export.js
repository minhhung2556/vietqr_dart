// Runs the upstream vietqr npm library and prints what the Dart port is built from and checked against:
// the Quick Link templates, the diacritic table used to clean text, and golden cases.
// Usage: node tool/upstream_export.js <path to a vietqr-node checkout>
'use strict';
const path = require('path');

const root = path.resolve(process.argv[2] || '.upstream/vietqr-node');
const { VietQR, generateQR, genQRText, findBank, BANKS } = require(path.join(root, 'index.js'));

function diacritics() {
  const table = {};
  const ranges = [[0x00c0, 0x024f], [0x1e00, 0x1eff]];
  for (const [from, to] of ranges) {
    for (let cp = from; cp <= to; cp++) {
      const ch = String.fromCodePoint(cp);
      const stripped = ch.normalize('NFD').replace(/[̀-ͯ]/g, '');
      if (stripped !== ch && /^[A-Za-z]+$/.test(stripped)) table[cp] = stripped;
    }
  }
  return table;
}

async function main() {
  const vietQR = new VietQR();
  const templates = (await vietQR.getTemplate()).data;

  const generateBodies = [
    {},
    { acqId: '970415' },
    { accountNo: '113366668888' },
    { accountNo: '113366668888', acqId: '970415' },
    { accountNo: '113366668888', acqId: '970415', accountName: 'QUY VAC XIN PHONG CHONG COVID', addInfo: 'Ung Ho Quy Vac Xin', amount: 79000 },
    { accountNo: '113366668888', acqId: 'ICB', accountName: 'Nguyễn Văn Ấn', addInfo: 'Chuyển khoản tiền nhà đ Đ', amount: '1500000' },
    { accountNo: '113366668888', acqId: 'vietinbank', accountName: 'Trần Thị Bích Ngọc', addInfo: 'Thanh toán hóa đơn #123 - tháng 12' },
    { accountNo: '113366668888', acqId: 'vcb', accountName: 'LÊ PHƯỚC THỌ 2', amount: 0 },
    { accountNo: '113366668888', acqId: 'vcb', accountName: 'Ana', addInfo: 'x' },
    { accountNo: '12', acqId: '970415', accountName: 'Nguyen Van A' },
    { accountNo: 'abc-123', acqId: '970415', accountName: 'Nguyen Van A' },
    { accountNo: '113366668888', acqId: '12345', accountName: 'Nguyen Van A' },
    { accountNo: '113366668888', acqId: 'unknownbank', accountName: 'Nguyen Van A' },
    { accountNo: '113366668888', acqId: '970415', accountName: 'Nguyen Van A', amount: '12a' },
    { accountNo: '113366668888', acqId: '970415', accountName: 'Nguyen Van A', amount: '12345678901234' },
    { accountNo: '113366668888', acqId: '970415', accountName: 'Nguyen Van A', addInfo: 'a'.repeat(95) },
    { accountNo: '113366668888', acqId: '970415', accountName: 'Nguyen Van A', addInfo: 'a'.repeat(96) },
    { accountNo: 'ALIAS01', acqId: ' 970436 ', accountName: 'Pham Dinh Hung', addInfo: 'cafe   sua  da', amount: 25000 },
    { accountNo: '0123456789', acqId: 'mbbank', accountName: 'Đặng Ngọc Ánh', addInfo: 'Ủng hộ quỹ', amount: 100000 },
  ];
  const generate = [];
  for (const body of generateBodies) {
    const result = await generateQR(Object.assign({}, body, { template: 'text' }));
    generate.push({ input: body, output: JSON.parse(JSON.stringify(result)) });
  }

  const textCases = [
    { acqId: '970415', accountNo: '113366668888', amount: 790000, addInfo: 'dong qop quy vac xin' },
    { acqId: '970436', accountNo: '0011002299881' },
    { acqId: '970422', accountNo: '0123456789', amount: 10000 },
    { acqId: '970407', accountNo: '1903456789012', amount: 9999999999999 },
    { acqId: '970436', accountNo: '1', amount: 1 },
    { acqId: 'VCB', accountNo: '123' },
    { acqId: '970436', accountNo: '' },
    { acqId: '970436', accountNo: '123', addInfo: 'đ' },
    { acqId: '970436', accountNo: '123', addInfo: 'a'.repeat(100) },
  ].map((input) => {
    let output;
    try {
      output = { text: genQRText(input) };
    } catch (err) {
      output = { error: err.constructor.name };
    }
    return { input, output };
  });

  const quickLinks = [
    { bank: '970415', accountName: 'QUY VAC XIN PHONG CHONG COVID', accountNumber: '113366668888', amount: '79000', memo: 'Ung Ho Quy Vac Xin', template: 'compact' },
    { bank: '970415', accountNumber: '113366668888' },
    { bank: 'vcb', accountNumber: '0011002299881', amount: '50000', memo: 'a&b=c d/é', template: 'compact2', media: '.jpg' },
    { bank: 'vcb', accountNumber: '0011002299881', template: 'print', media: '.svg' },
    { bank: 'vcb', accountNumber: '0011002299881', media: '.png' },
    { bank: 'vcb', accountNumber: '0011002299881', media: 'jpg' },
  ].map((input) => ({ input, output: vietQR.genQuickLink(input) }));

  const findKeys = ['970415', 'ICB', 'icb', 'VietinBank', 'vietinbank', ' Viet-Tin_Bank ', 'vcb', 'MBBank', 'mb bank', 'nope', '', null, '000000'];
  const find = findKeys.map((key) => {
    const bank = findBank(key === null ? undefined : key);
    return { input: key, output: bank ? bank.bin : null };
  });

  process.stdout.write(JSON.stringify({
    templates,
    diacritics: diacritics(),
    upstreamBankCount: BANKS.length,
    golden: { generate, genQRText: textCases, quickLink: quickLinks, findBank: find },
  }));
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
