import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'data/event_details.dart';
import 'pages/invitation_page.dart';
import 'pages/responses_page.dart';
import 'theme/app_theme.dart';

void main() {
  usePathUrlStrategy(); // `/responses` rather than `/#/responses`.
  runApp(const WeddingInvitationApp());
}

class WeddingInvitationApp extends StatelessWidget {
  const WeddingInvitationApp({super.key});

  static Route<void> _route(RouteSettings settings) => MaterialPageRoute(
    settings: settings,
    builder: (_) =>
        Uri.parse(settings.name ?? '/').path == '/responses' &&
            EventDetails.responsesUrl != null
        ? const ResponsesPage()
        : const InvitationPage(),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '${EventDetails.coupleShort} – Wedding Invitation',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    onGenerateRoute: _route,
    // Opening `/responses` directly must not also build `/` beneath it.
    onGenerateInitialRoutes: (name) => [_route(RouteSettings(name: name))],
  );
}
