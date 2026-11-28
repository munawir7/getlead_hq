/// A printed QR label (GL-0001 … GL-0200) and the asset it is mapped to.
class QrLabelEntity {
  final String code;
  final int? assetId;
  final String? assetTag;
  final String? assetName;

  const QrLabelEntity({required this.code, this.assetId, this.assetTag, this.assetName});

  bool get isMapped => assetId != null;
}

/// Turns whatever the camera read into a label code.
///
/// The label may contain just the code ("GL-0007") or a URL that includes
/// it ("https://hq.getlead.co.uk/qr/GL-0007"); both give "GL-0007".
abstract final class QrCodeParser {
  static final RegExp _labelPattern = RegExp(r'GL-\d{4}', caseSensitive: false);

  static String? parse(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return null;
    final match = _labelPattern.firstMatch(value);
    return match?.group(0)?.toUpperCase();
  }
}
