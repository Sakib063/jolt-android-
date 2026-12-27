import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'show_error.dart';

/// Opens a web page, or the phone or email app for tel: and mailto: links.
Future<void> openLink(BuildContext context, String url) async {
  try {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) throw Exception('No app can open $url');
  } catch (_) {
    if (context.mounted) showError(context, 'No app could open this');
  }
}
