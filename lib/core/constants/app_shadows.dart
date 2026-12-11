import 'package:flutter/painting.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';

/// The app's shadows, so cards lift the same way on every screen.
abstract final class AppShadows {
  /// White cards on the page background.
  static const List<BoxShadow> card = [
    BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: Offset(0, 4)),
  ];

  /// The login card, lifted a little more.
  static const List<BoxShadow> loginCard = [
    BoxShadow(color: AppColors.shadow, blurRadius: 30, offset: Offset(0, 10)),
  ];

  /// Cards floating over the page (the top message card).
  static const List<BoxShadow> floating = [
    BoxShadow(color: AppColors.shadowFloating, blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: AppColors.shadowFloatingEdge, blurRadius: 4, offset: Offset(0, 1)),
  ];
}
