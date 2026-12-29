import 'package:http/http.dart' as http;

/// Posts a URL-encoded form, throwing when the server rejects it.
Future<void> postForm(Uri url, Map<String, String> fields) async {
  final res = await http.post(url, body: fields);
  if (res.statusCode >= 400) {
    throw http.ClientException('Form rejected: ${res.statusCode}', url);
  }
}
