import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/event_details.dart';
import '../../services/rsvp_service.dart';
import '../../theme/app_theme.dart';
import '../common.dart';
import '../motion.dart';
import 'sheet_frame.dart';

enum _Status { idle, submitting, success, error }

/// RSVP form. What the guest typed is kept if the sheet is closed by accident.
class RsvpSheet extends StatefulWidget {
  const RsvpSheet({super.key, required this.isOpen, required this.onClose});

  final bool isOpen;
  final VoidCallback onClose;

  @override
  State<RsvpSheet> createState() => _RsvpSheetState();
}

class _RsvpSheetState extends State<RsvpSheet> {
  static const _hadir = 'HADIR';
  static const _tidakHadir = 'TIDAK HADIR';
  static const _maxPax = 99;
  static const _viaWhatsApp = EventDetails.rsvpFormUrl == null;

  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _ucapan = TextEditingController();
  String? _kehadiran;

  /// Null until the guest first chooses "Hadir".
  int? _pax;
  _Status _status = _Status.idle;
  Timer? _closeTimer;

  @override
  void dispose() {
    _closeTimer?.cancel();
    _nama.dispose();
    _ucapan.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _status = _Status.submitting);
    try {
      await RsvpService.instance.submit(
        nama: _nama.text,
        kehadiran: _kehadiran!,
        pax: _kehadiran == _hadir ? '$_pax' : '',
        ucapan: _ucapan.text,
      );
    } catch (e) {
      debugPrint('Error submitting form: $e');
      if (mounted) setState(() => _status = _Status.error);
      return;
    }
    if (!mounted) return;
    setState(() => _status = _Status.success);
    _closeTimer = Timer(const Duration(seconds: _viaWhatsApp ? 5 : 2), _finish);
  }

  void _finish() {
    // Only close the sheet if the guest has not already closed it: another
    // panel may be open by now.
    if (widget.isOpen) widget.onClose();
    setState(() {
      _nama.clear();
      _ucapan.clear();
      _kehadiran = null;
      _pax = null;
      _status = _Status.idle;
    });
  }

  @override
  Widget build(BuildContext context) => SheetFrame(
    isOpen: widget.isOpen,
    onClose: widget.onClose,
    icon: LucideIcons.heart,
    eyebrow: 'Maklumat Kehadiran',
    title: 'RSVP',
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            _field(
              context,
              'Nama',
              required: true,
              child: TextFormField(
                controller: _nama,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                style: _inputStyle,
                decoration: _decoration('Nama anda'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Sila masukkan nama anda' : null,
              ),
            ),
            _field(
              context,
              'Kehadiran',
              required: true,
              child: DropdownButtonFormField<String>(
                // Rebuilds the field when the form is cleared.
                key: ValueKey(_kehadiran),
                value: _kehadiran,
                isExpanded: true,
                style: _inputStyle,
                borderRadius: BorderRadius.circular(16),
                dropdownColor: Colors.white,
                decoration: _decoration('Pilih kehadiran'),
                hint: Text(
                  'Pilih kehadiran',
                  style: _inputStyle.copyWith(color: AppColors.stone500),
                ),
                items: const [
                  DropdownMenuItem(value: _hadir, child: Text('Hadir')),
                  DropdownMenuItem(
                    value: _tidakHadir,
                    child: Text('Tidak Hadir'),
                  ),
                ],
                onChanged: (value) => setState(() {
                  _kehadiran = value;
                  if (value == _hadir) _pax ??= 1;
                }),
                validator: (v) => v == null ? 'Sila pilih kehadiran' : null,
              ),
            ),
            if (_kehadiran == _hadir)
              _field(
                context,
                'Bilangan Pax',
                required: true,
                child: _paxStepper(),
              ),
            _field(
              context,
              'Ucapan Kepada Pengantin',
              child: TextFormField(
                controller: _ucapan,
                minLines: 4,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                style: _inputStyle,
                decoration: _decoration('Tulis ucapan anda di sini...'),
              ),
            ),
            _submitButton(context),
            if (_status == _Status.success)
              const MessageBox.success(
                _viaWhatsApp
                    ? 'Sila tekan butang hantar di WhatsApp untuk melengkapkan RSVP anda.'
                    : 'RSVP anda telah berjaya dihantar! 🎉',
              ),
            if (_status == _Status.error)
              const MessageBox.error('Maaf, terdapat masalah. Sila cuba lagi.'),
          ],
        ),
      ),
    ),
  );

  /// Not scaled: iPhones zoom the page in on inputs smaller than 16.
  static final _inputStyle = AppText.sans(
    16,
    color: AppColors.stone800,
  ).copyWith(fontSize: 16);

  InputDecoration _decoration(String hint) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: _inputStyle.copyWith(color: AppColors.stone400),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      enabledBorder: border(AppColors.stone200),
      focusedBorder: border(AppColors.maroon, 1.5),
      errorBorder: border(AppColors.rose600),
      focusedErrorBorder: border(AppColors.rose600, 1.5),
    );
  }

  Widget _field(
    BuildContext context,
    String label, {
    required Widget child,
    bool required = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Text.rich(
        TextSpan(
          text: label.toUpperCase(),
          children: [
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.rose600),
              ),
          ],
        ),
        style: AppText.sans(context.responsive(11, 12), tracking: 0.1),
      ),
      child,
    ],
  );

  Widget _paxStepper() {
    final pax = _pax ?? 1;
    return Row(
      spacing: 12,
      children: [
        _stepButton(
          Icons.remove,
          'Kurangkan pax',
          pax > 1 ? () => setState(() => _pax = pax - 1) : null,
        ),
        Expanded(
          child: Container(
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.stone200),
            ),
            child: Text(
              '$pax',
              style: AppText.sans(
                18,
                weight: FontWeight.w600,
                color: AppColors.stone800,
              ),
            ),
          ),
        ),
        _stepButton(
          Icons.add,
          'Tambah pax',
          pax < _maxPax ? () => setState(() => _pax = pax + 1) : null,
        ),
      ],
    );
  }

  Widget _stepButton(IconData icon, String label, VoidCallback? onTap) =>
      Tappable(
        onTap: onTap,
        label: label,
        radius: 12,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.stone300),
            ),
            child: Icon(icon, size: 20, color: AppColors.stone700),
          ),
        ),
      );

  Widget _submitButton(BuildContext context) {
    final (icon, text) = switch (_status) {
      _Status.submitting => (
        const SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
        'Menghantar...',
      ),
      _Status.success => (
        const Icon(Icons.favorite, size: 20, color: Colors.white),
        'Terima Kasih!',
      ),
      _ => (
        const Icon(LucideIcons.send, size: 20, color: Colors.white),
        _viaWhatsApp ? 'Hantar melalui WhatsApp' : 'Hantar RSVP',
      ),
    };
    final busy = _status == _Status.submitting || _status == _Status.success;

    return Tappable(
      onTap: busy ? null : _submit,
      label: text,
      pressedScale: 0.98,
      child: Opacity(
        opacity: busy ? 0.6 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [AppColors.maroon, AppColors.maroonDark],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x335A1020),
                offset: Offset(0, 8),
                blurRadius: 15,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              icon,
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: AppText.sans(
                    context.responsive(12, 13),
                    weight: FontWeight.w500,
                    tracking: 0.04,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
