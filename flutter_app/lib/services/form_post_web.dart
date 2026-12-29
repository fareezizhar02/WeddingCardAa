import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Google Forms sends no CORS headers, so the browser only allows this as an
/// opaque `no-cors` request: it is delivered, but its response is unreadable.
///
/// A `URLSearchParams` body makes the browser set the form content type.
Future<void> postForm(Uri url, Map<String, String> fields) async {
  final body = web.URLSearchParams();
  for (final MapEntry(:key, :value) in fields.entries) {
    body.append(key, value);
  }
  await web.window
      .fetch(
        url.toString().toJS,
        web.RequestInit(method: 'POST', mode: 'no-cors', body: body),
      )
      .toDart;
}
