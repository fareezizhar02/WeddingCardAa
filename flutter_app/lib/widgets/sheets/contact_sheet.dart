import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/event_details.dart';
import '../../services/links.dart';
import '../../theme/app_theme.dart';
import '../motion.dart';
import 'sheet_frame.dart';

/// Family representatives, reachable by phone or WhatsApp.
class ContactSheet extends StatelessWidget {
  const ContactSheet({super.key, required this.isOpen, required this.onClose});

  final bool isOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => SheetFrame(
    isOpen: isOpen,
    onClose: onClose,
    icon: LucideIcons.heart,
    eyebrow: 'Hubungi',
    title: 'Wakil Keluarga',
    child: Column(
      children: [
        for (final (index, contact) in EventDetails.contacts.indexed) ...[
          if (index > 0)
            Divider(
              height: 1,
              thickness: 1,
              color: AppColors.stone200.withValues(alpha: 0.5),
            ),
          _contactRow(contact),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Text(
            'Sila hubungi sekiranya terdapat sebarang pertanyaan',
            textAlign: TextAlign.center,
            style: AppText.sans(11, tracking: 0.025, color: AppColors.ink),
          ),
        ),
      ],
    ),
  );

  Widget _contactRow(Contact contact) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
    child: Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(contact.name, style: AppText.serif(17)),
              Text(
                contact.role.toUpperCase(),
                style: AppText.sans(11, tracking: 0.12, color: AppColors.ink),
              ),
            ],
          ),
        ),
        _roundButton(
          LucideIcons.phone,
          'Telefon ${contact.name}',
          () => callPhone(contact.phone),
        ),
        _roundButton(
          LucideIcons.messageCircle,
          'WhatsApp ${contact.name}',
          () => openWhatsApp(contact.phone),
        ),
      ],
    ),
  );

  Widget _roundButton(IconData icon, String label, VoidCallback onTap) =>
      Tappable(
        onTap: onTap,
        label: label,
        pressedScale: 0.95,
        hoverScale: 1.05,
        radius: 999,
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.maroon,
          ),
          child: Icon(icon, size: 17, color: AppColors.ivory),
        ),
      );
}
