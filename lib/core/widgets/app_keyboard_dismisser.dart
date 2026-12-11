import 'package:flutter/widgets.dart';

/// Closes the keyboard when the user taps outside a text field, like most
/// business apps. Wraps the whole app (MaterialApp.builder), so every
/// screen, dialog and bottom sheet behaves the same.
///
/// Taps on buttons, fields and other tappable widgets are handled by those
/// widgets as usual (they win the tap); only taps on empty or plain areas
/// reach this detector and close the keyboard.
class AppKeyboardDismisser extends StatelessWidget {
  final Widget child;

  const AppKeyboardDismisser({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: child,
    );
  }
}
