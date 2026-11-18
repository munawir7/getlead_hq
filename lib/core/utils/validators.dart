
import 'package:flutter/services.dart';

import '../constants/app_strings.dart';

abstract final class Validators {
  static final RegExp _digitsOnly = RegExp(r'^\d+$');

  static String? mobile(String? value){
    final text = value?.trim() ?? '';
    if (text.isEmpty) return AppStrings.mobileRequired;
    if (text.length != 10 || !_digitsOnly.hasMatch(text)){
      return AppStrings.mobileInvalid;

    }
    return null;
  }
  static String? pin(String? value){
     final text = value ?? '';
     if (text.isEmpty) return AppStrings.pinRequired;
     if (text.length != 4 || !_digitsOnly.hasMatch(text)){
      return AppStrings.pinInvalid;
     }
     return null;

  }

}
abstract final class InputFormatters {
  

  static final List<TextInputFormatter> digitsOnly = [
    FilteringTextInputFormatter.digitsOnly
  ];
}