import 'package:flutter/material.dart';

import '../../data/event_details.dart';
import '../../theme/app_theme.dart';
import '../common.dart';
import '../scroll_card.dart';

/// Prayer for the couple, in its own scrollable card.
class DoaSection extends StatelessWidget {
  const DoaSection({super.key, this.onLeave});

  /// See [ScrollCard.onLeave].
  final ValueChanged<int>? onLeave;

  @override
  Widget build(BuildContext context) {
    final small = context.responsive(14.0, 15.0);

    Widget body(String text) => Text(
      text,
      textAlign: TextAlign.center,
      style: AppText.sans(
        context.responsive(15, 16),
        height: 1.625,
        color: AppColors.ink,
      ),
    );
    Widget arabic(String text, [double? size]) => Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
      style: AppText.arabic(size ?? context.responsive(18, 20)),
    );
    Widget name(String text) => Text(
      text,
      textAlign: TextAlign.center,
      style: AppText.serif(context.responsive(18, 20)),
    );
    Widget source(String text) => Text(
      text,
      textAlign: TextAlign.center,
      style: AppText.sans(small, tracking: 0.06, color: AppColors.ink),
    );

    return ScrollCard(
      title: 'Doa',
      // Leaves room for the floating buttons on small phones.
      maxHeight:
          context.screenHeight *
          (context.isTiny && !context.isSideways ? 0.44 : 0.52),
      cue: 'Swipe untuk baca doa',
      onLeave: onLeave,
      child: Column(
        spacing: 20,
        children: [
          arabic(
            'بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ',
            context.responsive(20, 22),
          ),
          body('Dengan nama Allah Yang Maha Pemurah lagi Maha Penyayang'),
          const SoftDivider(),
          body(
            'Ya Allah Ya Rahman Ya Rahim,\n'
            'kami memohon kepada-Mu agar Engkau limpahkan keberkatan dan '
            'rahmat ke atas perkahwinan:',
          ),
          Column(
            spacing: 8,
            children: [
              name(EventDetails.brideFull),
              Text(
                'DAN PASANGANNYA',
                textAlign: TextAlign.center,
                style: AppText.sans(small, tracking: 0.1, color: AppColors.ink),
              ),
              name(EventDetails.groomFull),
            ],
          ),
          body(
            'Sebagaimana doa Rasulullah ﷺ kepada pasangan yang baru '
            'mendirikan rumah tangga:',
          ),
          arabic(
            'بَارَكَ اللَّهُ لَكَ وَبَارَكَ عَلَيْكَ وَجَمَعَ بَيْنَكُمَا فِي الْخَيْرِ',
          ),
          body(
            '“Semoga Allah memberkati kamu, melimpahkan keberkatan ke atas '
            'perkahwinan kamu, dan menghimpunkan kamu berdua dalam kebaikan.”',
          ),
          source('(Hadis Riwayat Tirmizi, Hadis Hasan Sahih)'),
          Column(
            spacing: 16,
            children: [
              body(
                'Ya Allah, jadikanlah perkahwinan mereka kekal hingga ke akhir '
                'hayat, peliharalah mereka daripada perpisahan dan '
                'perselisihan.',
              ),
              body(
                'Kurniakanlah kepada mereka hati yang saling memahami, mampu '
                'bergelak tawa bersama, dan bersabar serta setia dalam susah '
                'dan senang.',
              ),
              body(
                'Lapangkanlah rezeki mereka, berkatilah setiap usaha dan '
                'langkah kehidupan mereka, serta kurniakan kejayaan di dunia '
                'dan di akhirat.',
              ),
              body(
                'Ya Allah, jadikanlah perkahwinan ini sumber kebaikan kepada '
                'agama-Mu, memberi manfaat kepada keluarga, serta membawa '
                'kebaikan dan contoh yang baik kepada masyarakat.',
              ),
              body(
                'Dan sekiranya Engkau kurniakan mereka zuriat, maka jadikanlah '
                'anak-anak mereka elok rupa parasnya, mulia akhlaknya, taat '
                'kepada ibu bapa, serta berjuang dan beristiqamah di '
                'jalan-Mu.',
              ),
            ],
          ),
          Column(
            spacing: 12,
            children: [
              arabic(
                'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ\n'
                'وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
              ),
              body(
                '“Wahai Tuhan kami, kurniakanlah kepada kami pasangan dan '
                'zuriat sebagai penyejuk mata, dan jadikanlah kami pemimpin '
                'bagi orang-orang yang bertakwa.”',
              ),
              source('(Surah Al-Furqan, 25:74)'),
            ],
          ),
          arabic('آمِيْن يَا رَبَّ العَالَمِيْن'),
          body('Kabulkanlah doa kami,\nwahai Tuhan sekalian alam.'),
        ],
      ),
    );
  }
}
