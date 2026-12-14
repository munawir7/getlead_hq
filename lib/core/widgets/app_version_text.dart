import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/app_version.dart';

/// "Version 1.0.2 (3)". Shows nothing until the version is read.
class AppVersionText extends StatelessWidget {
  final TextStyle style;

  /// Only the number ("1.0.2 (3)"), without the "Version" word.
  final bool numberOnly;

  const AppVersionText({super.key, this.style = AppTextStyles.taskMeta, this.numberOnly = false});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: AppVersion.load(),
      builder: (context, snapshot) {
        final version = snapshot.data;
        if (version == null) return const SizedBox.shrink();
        return Text(numberOnly ? version : AppStrings.appVersion(version), style: style);
      },
    );
  }
}
