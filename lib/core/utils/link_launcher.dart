import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in the phone's browser; shows a message if it can't.
Future<void> openExternalLink(BuildContext context, String url) async {
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    AppSnackBar.show(context, AppStrings.couldNotOpenLink, isError: true);
  }
}
