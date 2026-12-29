import 'dart:convert';

import 'package:share_plus/share_plus.dart';

/// Opens the system share sheet, from which the event can be added to a
/// calendar app.
Future<void> saveIcsFile(String name, String content) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(utf8.encode(content), mimeType: 'text/calendar')],
      fileNameOverrides: [name],
    ),
  );
}
