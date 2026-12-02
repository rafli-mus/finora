import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/states.dart';

/// Ditampilkan jika database lokal gagal dibuka saat aplikasi dimulai.
class BootErrorApp extends StatelessWidget {
  const BootErrorApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Scaffold(
        body: SafeArea(
          child: ErrorState(
            message: 'Penyimpanan lokal tidak dapat dibuka. Tutup lalu buka '
                'kembali aplikasi.\n\nDetail: $error',
          ),
        ),
      ),
    );
  }
}
