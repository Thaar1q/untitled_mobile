import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../data/mahasiswa_aktif_data.dart';
import '../../mahasiswa/data/mahasiswa_model.dart';

class MahasiswaAktifPage extends StatelessWidget {
  const MahasiswaAktifPage({super.key});

  @override
  Widget build(BuildContext context) {
    final list = MahasiswaAktifData.getMahasiswaAktif();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Mahasiswa Aktif',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Row(
              children: [
                Text(
                  '${list.length} Mahasiswa aktif',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ), // Text
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ), // BoxDecoration
                  child: Text(
                    'Aktif',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.successColor,
                    ),
                  ), // Text
                ), // Container
              ],
            ), // Row
          ), // Padding
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) =>
                  _AktifCard(mahasiswa: list[index]),
            ), // ListView.separated
          ), // Expanded
        ],
      ), // Column
    ); // Scaffold
  }
}

class _AktifCard extends StatelessWidget {
  final MahasiswaModel mahasiswa;
  const _AktifCard({required this.mahasiswa});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ), // BoxDecoration
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.successColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ), // BoxDecoration
            child: Icon(
              Icons.how_to_reg_outlined,
              size: 20,
              color: AppTheme.successColor,
            ),
          ), // Container
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mahasiswa.nama,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${mahasiswa.nim}  •  ${mahasiswa.prodi}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ), // Column
          ), // Expanded
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
            ), // BoxDecoration
            child: Text(
              'Semester ${mahasiswa.semester}',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppTheme.successColor,
                fontWeight: FontWeight.w500,
              ),
            ), // Text
          ), // Container
        ],
      ), // Row
    ); // Container
  }
}
