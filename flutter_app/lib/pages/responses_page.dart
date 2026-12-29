import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/sections/responses_section.dart';

/// `/responses`: attendance totals and all wishes, for the hosts.
class ResponsesPage extends StatefulWidget {
  const ResponsesPage({super.key});

  @override
  State<ResponsesPage> createState() => _ResponsesPageState();
}

class _ResponsesPageState extends State<ResponsesPage> {
  final _section = GlobalKey<ResponsesSectionState>();
  bool _loading = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SizedBox.expand(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          context.responsive(16, 24),
          context.responsive(32, 48) + MediaQuery.paddingOf(context).top,
          context.responsive(16, 24),
          context.responsive(112, 128),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 672),
            child: Column(
              spacing: 32,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FadeIn(
                      offset: const Offset(-20, 0),
                      child: PillButton(
                        leading: const Icon(
                          LucideIcons.arrowLeft,
                          size: 16,
                          color: AppColors.maroon,
                        ),
                        text: 'Kembali',
                        onTap: () =>
                            Navigator.pushReplacementNamed(context, '/'),
                      ),
                    ),
                    FadeIn(
                      offset: const Offset(20, 0),
                      child: PillButton(
                        leading: _refreshIcon(),
                        text: 'Refresh',
                        onTap: _loading
                            ? null
                            : () => _section.currentState?.reload(),
                      ),
                    ),
                  ],
                ),
                ResponsesSection(
                  key: _section,
                  showAttendance: true,
                  onLoadingChanged: (v) => setState(() => _loading = v),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _refreshIcon() {
    const icon = Icon(LucideIcons.refreshCw, size: 16, color: AppColors.maroon);
    if (!_loading) return icon;
    return Looping(
      duration: const Duration(seconds: 1),
      builder: (context, t, child) =>
          Transform.rotate(angle: t * 6.28318, child: child),
      child: icon,
    );
  }
}
