import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/event_details.dart';
import '../../services/links.dart';
import '../../theme/app_theme.dart';
import 'sheet_frame.dart';

/// Address with links to Waze and Google Maps.
class LocationSheet extends StatelessWidget {
  const LocationSheet({super.key, required this.isOpen, required this.onClose});

  final bool isOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => SheetFrame(
    isOpen: isOpen,
    onClose: onClose,
    icon: LucideIcons.mapPin,
    title: 'Lokasi',
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 20,
        children: [
          SheetInfoCard(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  EventDetails.addressCard,
                  textAlign: TextAlign.center,
                  style: AppText.serif(16),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Klik untuk arah tuju',
                style: AppText.sans(11, tracking: 0.1, color: AppColors.ink),
              ),
            ],
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: SheetActionTile(
                  logo: Image.asset('assets/images/Waze.png'),
                  text: 'Waze',
                  onTap: () => openLink(EventDetails.wazeUrl),
                ),
              ),
              Expanded(
                child: SheetActionTile(
                  logo: Image.asset('assets/images/GMaps.png'),
                  text: 'Google Maps',
                  onTap: () => openLink(EventDetails.googleMapsUrl),
                ),
              ),
            ],
          ),
          Text(
            'Tip: Gunakan Google Maps untuk navigasi yang lebih tepat.',
            textAlign: TextAlign.center,
            style: AppText.sans(11, height: 1.625, color: AppColors.ink),
          ),
        ],
      ),
    ),
  );
}
