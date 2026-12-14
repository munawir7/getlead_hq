import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The installed app's version, e.g. "1.0.2 (3)": read from the build,
/// so it is always the version the staff member is running.
abstract final class AppVersion {
  static Future<String>? _cached;

  static Future<String> load() => _cached ??= _read();

  /// Forgets the cached version (each test mocks its own).
  @visibleForTesting
  static void reset() => _cached = null;

  static Future<String> _read() async {
    final info = await PackageInfo.fromPlatform();
    return info.buildNumber.isEmpty ? info.version : '${info.version} (${info.buildNumber})';
  }
}
