import 'package:flutter/material.dart';

import '../../models/rsvp_response.dart';
import '../../services/rsvp_service.dart';
import '../../theme/app_theme.dart';
import '../common.dart';
import '../motion.dart';
import '../scroll_card.dart';

/// Loads the RSVPs and shows the wishes, plus the attendance totals when
/// [showAttendance] is set. Reloads after a new RSVP is sent.
class ResponsesSection extends StatefulWidget {
  const ResponsesSection({
    super.key,
    this.showAttendance = false,
    this.onLoadingChanged,
  });

  final bool showAttendance;
  final ValueChanged<bool>? onLoadingChanged;

  @override
  State<ResponsesSection> createState() => ResponsesSectionState();
}

class ResponsesSectionState extends State<ResponsesSection> {
  final _service = RsvpService.instance;
  List<RsvpResponse> _responses = const [];
  String? _error;
  bool _loading = true;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _service.submissions.addListener(reload);
    _fetch();
  }

  @override
  void dispose() {
    _service.submissions.removeListener(reload);
    super.dispose();
  }

  void reload() {
    setState(() {
      _loading = true;
      _error = null;
    });
    widget.onLoadingChanged?.call(true);
    _fetch();
  }

  Future<void> _fetch() async {
    final request = ++_request;
    List<RsvpResponse>? responses;
    String? error;
    try {
      responses = await _service.fetchResponses();
    } on RsvpException catch (e) {
      error = e.message;
    }
    // Ignore a slow reply that a newer request has replaced.
    if (!mounted || request != _request) return;
    setState(() {
      _responses = responses ?? _responses;
      _error = error;
      _loading = false;
    });
    widget.onLoadingChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const LoadingResponses();
    if (_error case final error?) {
      return MessageBox.error(
        error,
        action: PillButton(
          leading: const Icon(Icons.refresh, size: 16, color: AppColors.maroon),
          text: 'Cuba Lagi',
          onTap: reload,
        ),
      );
    }
    return FadeIn(
      offset: const Offset(0, 12),
      duration: const Duration(milliseconds: 750),
      child: Column(
        spacing: context.responsive(24, 28),
        children: [
          if (widget.showAttendance) _Attendance(_responses),
          _Wishes(_responses.wishes),
        ],
      ),
    );
  }
}

class _Attendance extends StatelessWidget {
  const _Attendance(this.responses);

  final List<RsvpResponse> responses;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      Text(
        'KEHADIRAN',
        style: AppText.sans(context.responsive(14, 15), tracking: 0.1),
      ),
      Container(
        padding: EdgeInsets.all(context.responsive(20, 24)),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.stone200.withValues(alpha: 0.7)),
        ),
        child: Row(
          children: [
            Expanded(child: _total(context, responses.attendingPax, 'Hadir')),
            Expanded(
              child: _total(
                context,
                responses.notAttendingCount,
                'Tidak Hadir',
              ),
            ),
          ],
        ),
      ),
      const SoftDivider(maxWidth: 320, padding: 0),
    ],
  );

  Widget _total(BuildContext context, int value, String label) => Column(
    spacing: 8,
    children: [
      Text(
        '$value',
        style: AppText.serif(context.responsive(44, 52), height: 1),
      ),
      Text(
        label.toUpperCase(),
        textAlign: TextAlign.center,
        style: AppText.sans(
          context.responsive(14, 15),
          tracking: 0.1,
          color: AppColors.ink,
        ),
      ),
    ],
  );
}

class _Wishes extends StatelessWidget {
  const _Wishes(this.wishes);

  final List<RsvpResponse> wishes;

  @override
  Widget build(BuildContext context) => ScrollCard(
    title: 'Ucapan',
    maxHeight: context.screenHeight * 0.53,
    child: wishes.isEmpty
        ? Text(
            'Belum ada ucapan lagi.',
            textAlign: TextAlign.center,
            style: AppText.sans(
              context.responsive(15, 16),
              height: 1.625,
              color: AppColors.ink,
            ),
          )
        : Column(
            children: [
              for (final (index, wish) in wishes.indexed) ...[
                if (index > 0) const SoftDivider(maxWidth: 240, padding: 18),
                Text(
                  '“${wish.ucapan}”',
                  textAlign: TextAlign.center,
                  style: AppText.sans(
                    context.responsive(15, 16),
                    height: 1.625,
                    style: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  wish.nama.isEmpty ? 'Tetamu' : wish.nama,
                  textAlign: TextAlign.center,
                  style: AppText.serif(context.responsive(16, 17)),
                ),
              ],
            ],
          ),
  );
}
