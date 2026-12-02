import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../models/user_profile.dart';

/// Tips keuangan singkat yang relevan dengan kebiasaan finansial di
/// Indonesia, disesuaikan dengan status pengguna. Berganti setiap hari.
class TipCard extends StatelessWidget {
  const TipCard({super.key, required this.occupation, required this.dayOfYear});

  final UserOccupation occupation;
  final int dayOfYear;

  static const Map<UserOccupation, List<String>> _tips = {
    UserOccupation.student: [
      'Begitu uang saku masuk, sisihkan dulu minimal 10% untuk tabungan.',
      'Masak sendiri atau bawa bekal 2–3 kali seminggu bisa menghemat biaya makan.',
      'Catat jajan kecil seperti kopi & parkir — totalnya sering mengejutkan.',
      'Siapkan dana UKT sejak awal semester supaya tidak mendadak.',
    ],
    UserOccupation.worker: [
      'Coba pola 50/30/20: kebutuhan, keinginan, dan tabungan dari gaji bulanan.',
      'Bayar tagihan listrik & internet di awal bulan agar tidak lupa.',
      'Bangun dana darurat minimal 3 kali pengeluaran bulanan.',
      'Tinjau langganan digital yang jarang dipakai setiap akhir bulan.',
    ],
    UserOccupation.business: [
      'Pisahkan uang usaha dan uang pribadi agar arus kas jelas.',
      'Catat setiap pembayaran QRIS & transfer pelanggan di hari yang sama.',
      'Sisihkan sebagian hasil usaha untuk modal putar bulan depan.',
      'Gunakan kategori "Hasil Usaha" untuk memantau pendapatan harian.',
    ],
    UserOccupation.other: [
      'Tetapkan anggaran per kategori agar belanja lebih terkendali.',
      'Catat pengeluaran setiap hari — cukup 1 menit sebelum tidur.',
      'Sisihkan sebagian pemasukan untuk sedekah & donasi rutin.',
      'Bandingkan pengeluaran bulan ini dengan bulan lalu di Statistik.',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final list = _tips[occupation] ?? _tips[UserOccupation.other]!;
    final tip = list[dayOfYear.abs() % list.length];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.palette.brandSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: context.colors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tips hari ini', style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(tip, style: context.text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
