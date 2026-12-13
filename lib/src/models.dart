/// Data types returned by the library.
library;

/// A bank listed by the VietQR bank list API.
class Bank {
  /// Creates a bank record.
  const Bank({
    required this.id,
    required this.name,
    required this.code,
    required this.bin,
    required this.shortName,
    this.swiftCode,
    this.logo,
    this.logoSvg,
    this.roundLogo,
    this.roundLogoSvg,
    this.isTransfer = 0,
    this.transferSupported = 0,
    this.lookupSupported = 0,
    this.support = 0,
  });

  /// Reads a bank from the JSON used by `api.vietqr.io/v2/banks`.
  factory Bank.fromJson(Map<String, dynamic> json) => Bank(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: json['name'] as String? ?? '',
        code: json['code'] as String? ?? '',
        bin: json['bin'] as String? ?? '',
        shortName:
            (json['shortName'] ?? json['short_name']) as String? ?? '',
        swiftCode: json['swift_code'] as String?,
        logo: json['logo'] as String?,
        logoSvg: json['logoSvg'] as String?,
        roundLogo: json['roundLogo'] as String?,
        roundLogoSvg: json['roundLogoSvg'] as String?,
        isTransfer: (json['isTransfer'] as num?)?.toInt() ?? 0,
        transferSupported: (json['transferSupported'] as num?)?.toInt() ?? 0,
        lookupSupported: (json['lookupSupported'] as num?)?.toInt() ?? 0,
        support: (json['support'] as num?)?.toInt() ?? 0,
      );

  /// Numeric id in the VietQR bank list.
  final int id;

  /// Full legal name of the bank.
  final String name;

  /// Short code such as `ICB`.
  final String code;

  /// 6-digit bank identification number (BIN), used as `acqId`.
  final String bin;

  /// Commonly used name such as `VietinBank`.
  final String shortName;

  /// SWIFT code, when known.
  final String? swiftCode;

  /// PNG logo URL.
  final String? logo;

  /// SVG logo URL.
  final String? logoSvg;

  /// Round PNG logo URL.
  final String? roundLogo;

  /// Round SVG logo URL.
  final String? roundLogoSvg;

  /// `1` when the bank can receive transfers through this list.
  final int isTransfer;

  /// `1` when transfers to this bank are supported.
  final int transferSupported;

  /// `1` when account lookup is supported.
  final int lookupSupported;

  /// Support level reported by the API.
  final int support;

  /// JSON in the shape of `api.vietqr.io/v2/banks`.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'bin': bin,
        'shortName': shortName,
        'short_name': shortName,
        if (swiftCode != null) 'swift_code': swiftCode,
        if (logo != null) 'logo': logo,
        if (logoSvg != null) 'logoSvg': logoSvg,
        if (roundLogo != null) 'roundLogo': roundLogo,
        if (roundLogoSvg != null) 'roundLogoSvg': roundLogoSvg,
        'isTransfer': isTransfer,
        'transferSupported': transferSupported,
        'lookupSupported': lookupSupported,
        'support': support,
      };

  @override
  String toString() => 'Bank($code, $bin, $shortName)';
}

/// Response of `getBanks`.
class BankListResponse {
  /// Creates a bank list response.
  const BankListResponse({
    required this.code,
    required this.desc,
    required this.data,
  });

  /// `'00'` on success.
  final String code;

  /// Human readable description.
  final String desc;

  /// The banks.
  final List<Bank> data;
}

/// A Quick Link image template.
class QrTemplate {
  /// Creates a template record.
  const QrTemplate({
    required this.name,
    required this.template,
    required this.size,
    required this.demo,
  });

  /// Display name such as `Compact 2`.
  final String name;

  /// Template id used in a Quick Link, such as `compact2`.
  final String template;

  /// Image size such as `540x640`.
  final String size;

  /// Demo link on img.vietqr.io.
  final String demo;

  /// JSON in the shape of the old `/v2/template` response.
  Map<String, dynamic> toJson() => {
        'name': name,
        'template': template,
        'size': size,
        'demo': demo,
      };
}

/// Response of `getTemplate`.
class TemplateListResponse {
  /// Creates a template list response.
  const TemplateListResponse({
    required this.code,
    required this.desc,
    required this.data,
  });

  /// `'00'` on success.
  final String code;

  /// Human readable description.
  final String desc;

  /// The templates.
  final List<QrTemplate> data;
}

/// QR data produced by `generateQR`.
class QrData {
  /// Creates QR data.
  const QrData({
    required this.acqId,
    required this.accountName,
    required this.qrCode,
    required this.qrDataURL,
  });

  /// Bank BIN.
  final String acqId;

  /// Cleaned account name (no tones, upper case).
  final String accountName;

  /// The QR text (EMVCo payload).
  final String qrCode;

  /// `data:` URL of the plain QR image, or `null` for the `text` template.
  final String? qrDataURL;
}

/// Result of `generateQR` and `genQRCodeBase64`.
///
/// The same `code` and `desc` values as the API are used. In the Node
/// package this is the `res.data` object, so `res.data.data.qrDataURL`
/// becomes `res.data!.qrDataURL`.
class GenerateResult {
  /// Creates a result.
  const GenerateResult({required this.code, required this.desc, this.data});

  /// `'00'` on success, otherwise an error code such as `'21'`.
  final String code;

  /// Human readable description.
  final String desc;

  /// QR data, present when [code] is `'00'`.
  final QrData? data;

  /// Whether the call succeeded.
  bool get isSuccess => code == '00';
}

/// A bank app that can be opened through a deeplink.
class BankApp {
  /// Creates a bank app record.
  const BankApp({
    required this.appId,
    required this.appName,
    required this.bankName,
    required this.autofill,
    required this.monthlyInstall,
    this.androidLogo,
    this.iosLogo,
  });

  /// Id used in the deeplink `app` parameter, such as `icb`.
  final String appId;

  /// App name such as `VietinBank iPay`.
  final String appName;

  /// Full name of the bank behind the app.
  final String bankName;

  /// Whether the app fills the transfer screen from the deeplink.
  final bool autofill;

  /// Monthly installs reported by VietQR (a popularity hint).
  final int monthlyInstall;

  /// App icon on Android, `null` when the app is not listed for Android.
  final String? androidLogo;

  /// App icon on iOS, `null` when the app is not listed for iOS.
  final String? iosLogo;

  /// Whether the app is listed for Android.
  bool get onAndroid => androidLogo != null;

  /// Whether the app is listed for iOS.
  bool get onIos => iosLogo != null;

  /// An app icon, preferring Android.
  String? get logo => androidLogo ?? iosLogo;

  /// Deeplink that only opens the app.
  String get deeplink => 'https://dl.vietqr.io/pay?app=$appId';
}
