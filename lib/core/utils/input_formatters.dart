import 'package:flutter/services.dart';

/// Keyboard filters for text boxes.
abstract final class InputFormatters {
  static final List<TextInputFormatter> digitsOnly = [FilteringTextInputFormatter.digitsOnly];
}
