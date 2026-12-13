/// The `VietQR` client, mirroring the class of the vietqr npm package.
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'banks.dart';
import 'data/templates.g.dart' as data;
import 'deeplink.dart' as deeplink;
import 'generate.dart';
import 'models.dart';

/// Platform filter for `getBankApps`.
enum BankAppPlatform {
  /// Apps listed for Android.
  android,

  /// Apps listed for iOS.
  ios,
}

const String _quickLink = 'https://img.vietqr.io/image';

/// Mirrors `new VietQR()` of the vietqr npm package.
///
/// Everything except [getBanks], [getBankApps] and the images drawn by
/// img.vietqr.io works offline.
class VietQR {
  /// Creates a client.
  ///
  /// [clientID] and [apiKey] are accepted for compatibility with the npm
  /// package and ignored. [client] replaces the HTTP client (useful in
  /// tests). [timeout] limits [getBanks] and [getBankApps] in total.
  VietQR({
    @Deprecated('Not needed, kept for parity with the npm package.')
    String clientID = '',
    @Deprecated('Not needed, kept for parity with the npm package.')
    String apiKey = '',
    http.Client? client,
    this.apiUrl = 'https://api.vietqr.io',
    this.timeout = const Duration(seconds: 2),
  }) : _client = client;

  final http.Client? _client;

  /// Base URL of the VietQR API used by [getBanks].
  final String apiUrl;

  /// Total time allowed for a request before the offline list is returned.
  final Duration timeout;

  /// Kept for callers of the old API; keys are never required.
  bool checkKey() => true;

  /// The root themes listed in the Quick Link docs. Works offline.
  Future<TemplateListResponse> getTemplate() async =>
      const TemplateListResponse(
        code: '00',
        desc: 'success',
        data: data.templates,
      );

  /// The live bank list from the API. When it cannot be reached (network
  /// error, timeout, bad response) the snapshot shipped with the package is
  /// returned in the same shape.
  Future<BankListResponse> getBanks() async {
    try {
      final body = await _getJson('$apiUrl/v2/banks');
      if (body is Map && body['code'] == '00' && body['data'] is List) {
        final list = (body['data'] as List)
            .map((e) => Bank.fromJson(e as Map<String, dynamic>))
            .toList();
        return BankListResponse(
          code: '00',
          desc: body['desc'] as String? ?? 'Get Bank list successful!',
          data: list,
        );
      }
      throw const FormatException('unexpected response');
    } on Object {
      return BankListResponse(
        code: '00',
        desc: 'Get Bank list successful! Total ${banks.length} banks',
        data: List<Bank>.of(banks),
      );
    }
  }

  /// Bank apps that can be opened with [genDeepLink], from the live
  /// deeplink service. Falls back to the bundled snapshot like [getBanks].
  Future<List<BankApp>> getBankApps({BankAppPlatform? platform}) async {
    List<BankApp> all = bankApps;
    try {
      final android = await _fetchApps(
          '${deeplink.deeplinkBaseUrl}/v2/android-app-deeplinks');
      final ios =
          await _fetchApps('${deeplink.deeplinkBaseUrl}/v2/ios-app-deeplinks');
      final ids = {...android.keys, ...ios.keys}.toList()..sort();
      all = [
        for (final id in ids)
          BankApp(
            appId: id,
            appName: (android[id] ?? ios[id])!['appName'] as String,
            bankName: (android[id] ?? ios[id])!['bankName'] as String,
            autofill: ((android[id] ?? ios[id])!['autofill'] as num) == 1,
            monthlyInstall:
                ((android[id] ?? ios[id])!['monthlyInstall'] as num).toInt(),
            androidLogo: android[id]?['appLogo'] as String?,
            iosLogo: ios[id]?['appLogo'] as String?,
          ),
      ];
    } on Object {
      all = bankApps;
    }
    return switch (platform) {
      null => List<BankApp>.of(all),
      BankAppPlatform.android => all.where((a) => a.onAndroid).toList(),
      BankAppPlatform.ios => all.where((a) => a.onIos).toList(),
    };
  }

  Future<Map<String, Map<String, dynamic>>> _fetchApps(String url) async {
    final body = await _getJson(url);
    final apps = (body as Map)['apps'] as List;
    return {
      for (final raw in apps)
        (raw as Map<String, dynamic>)['appId'] as String: raw,
    };
  }

  Future<Object?> _getJson(String url) async {
    final client = _client ?? http.Client();
    try {
      final response = await client.get(Uri.parse(url),
          headers: {'Accept': 'application/json'}).timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw http.ClientException(
          'Request failed with status code ${response.statusCode}',
        );
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } finally {
      if (_client == null) client.close();
    }
  }

  /// Generates the QR text and a plain QR image offline, with the same
  /// validation and result codes as `POST /v2/generate`.
  ///
  /// [template] `'text'` only returns the QR text; any other value gives a
  /// plain QR image (use [genQuickLink] for template images). [media] is
  /// `'png'` (default), `'jpg'` or `'svg'`.
  Future<GenerateResult> genQRCodeBase64({
    String bank = '',
    String accountName = '',
    String accountNumber = '',
    Object amount = '',
    String memo = '',
    String template = 'qr_only',
    String media = 'png',
  }) async =>
      generateQR(
        accountNo: accountNumber,
        accountName: accountName,
        acqId: bank,
        addInfo: memo,
        amount: amount,
        template: template,
        media: media,
      );

  /// Same as [genQRCodeBase64], with the template named `format`.
  Future<GenerateResult> genQRCodeBase64V1({
    String bank = '',
    String accountName = '',
    String accountNumber = '',
    Object amount = '',
    String memo = '',
    String format = 'qr_only',
    String media = 'png',
  }) async =>
      generateQR(
        accountNo: accountNumber,
        accountName: accountName,
        acqId: bank,
        addInfo: memo,
        amount: amount,
        template: format,
        media: media,
      );

  /// Builds an img.vietqr.io Quick Link for a template image. No request is
  /// made. [media] is `'.jpg'`, `'.svg'` or anything else for PNG.
  String genQuickLink({
    String bank = '',
    String accountName = '',
    String accountNumber = '',
    Object amount = '',
    String memo = '',
    String template = 'qr_only',
    String media = '',
  }) {
    final ext = media == '.jpg'
        ? 'jpg'
        : media == '.svg'
            ? 'svg'
            : 'png';
    final amountText = amount.toString();
    final query = <String>[
      if (amountText.isNotEmpty) 'amount=${Uri.encodeComponent(amountText)}',
      if (memo.isNotEmpty) 'addInfo=${Uri.encodeComponent(memo)}',
      if (accountName.isNotEmpty)
        'accountName=${Uri.encodeComponent(accountName)}',
    ].join('&');
    final path =
        [bank, accountNumber, template].map(Uri.encodeComponent).join('-');
    return '$_quickLink/$path.$ext${query.isEmpty ? '' : '?$query'}';
  }

  /// Builds a bank app deeplink, see [genDeepLink].
  String genDeepLink({
    required String bank,
    String accountNumber = '',
    Object? amount,
    String memo = '',
    String accountName = '',
    String? returnUrl,
    String? from,
  }) =>
      deeplink.genDeepLink(
        bank: bank,
        accountNumber: accountNumber,
        amount: amount,
        memo: memo,
        accountName: accountName,
        returnUrl: returnUrl,
        from: from,
      );
}
