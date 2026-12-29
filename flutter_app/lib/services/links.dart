import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in its app or a new tab. False if that failed.
Future<bool> openLink(String url) async {
  try {
    return await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (e) {
    debugPrint('Could not open $url: $e');
    return false;
  }
}

Future<void> callPhone(String phone) async {
  try {
    await launchUrl(
      Uri(scheme: 'tel', path: phone),
      webOnlyWindowName: '_self',
    );
  } catch (e) {
    debugPrint('Could not start a call: $e');
  }
}

/// Opens a chat with [phone], with [message] ready to send.
Future<bool> openWhatsApp(String phone, [String? message]) => openLink(
  'https://wa.me/${phone.replaceAll('+', '')}'
  '${message == null ? '' : '?text=${Uri.encodeComponent(message)}'}',
);
