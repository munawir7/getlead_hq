import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Blocks screenshots and screen recording while [child] is on screen, and
/// hides it in the recent-apps list (Android FLAG_SECURE, set in
/// MainActivity.kt). Used on screens where a PIN is typed.
///
/// Several secure screens can be open at once (for example the Change PIN
/// popup over another page): the flag is removed only when the last one
/// closes. On other platforms this does nothing.
class SecureScreen extends StatefulWidget {
  static const MethodChannel _channel = MethodChannel('getlead_hq/secure_screen');
  static int _open = 0;

  final Widget child;

  const SecureScreen({super.key, required this.child});

  /// How many secure screens are open now (for tests).
  @visibleForTesting
  static int get openCount => _open;

  static Future<void> _set(bool secure) async {
    try {
      await _channel.invokeMethod<void>(secure ? 'enable' : 'disable');
    } on MissingPluginException {
      // iOS, tests: no FLAG_SECURE.
    } on PlatformException {
      // Never let screenshot blocking break the screen.
    }
  }

  @override
  State<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends State<SecureScreen> {
  @override
  void initState() {
    super.initState();
    if (SecureScreen._open++ == 0) SecureScreen._set(true);
  }

  @override
  void dispose() {
    if (--SecureScreen._open == 0) SecureScreen._set(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
