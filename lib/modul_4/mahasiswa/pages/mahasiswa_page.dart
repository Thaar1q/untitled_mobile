import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../data/mahasiswa_data.dart';
import '../data/mahasiswa_model.dart';

class MahasiswaPage extends StatelessWidget {
  const MahasiswaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mahasiswaList = MahasiswaData.getMahasiswa();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Mahasiswa',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Text(
              '${mahasiswaList.length} Mahasiswa terdaftar',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ), // Text
          ), // Padding
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              itemCount: mahasiswaList.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) =>
                  _MahasiswaCard(mahasiswa: mahasiswaList[index]),
            ), // ListView.separated
          ), // Expanded
        ],
      ), // Column
    ); // Scaffold
  }
}

class _MahasiswaCard extends StatelessWidget {
  final MahasiswaModel mahasiswa;
  const _MahasiswaCard({required this.mahasiswa});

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ), // BoxDecoration
            child: const Icon(
              Icons.school_outlined,
              size: 20,
              color: AppTheme.accentColor,
            ),
          ), // Container
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        mahasiswa.nama,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ), // Text
                    ), // Expanded
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.accentColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ), // BoxDecoration
                      child: Text(
                        'Semester ${mahasiswa.semester}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.accentColor,
                        ),
                      ), // Text
                    ), // Container
                  ],
                ), // Row
                const SizedBox(height: 4),
                Text(
                  mahasiswa.nim,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  mahasiswa.prodi,
                  style: GoogleFonts.inter(fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  mahasiswa.email,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ), // Column
          ), // Expanded
        ],
      ), // Row
    ); // Container
  }
}
