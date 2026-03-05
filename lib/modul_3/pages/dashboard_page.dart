import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/dashboard_provider.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Dashboard',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          final total =
              provider.mahasiswa + provider.dosen + provider.matakuliah;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ), // BoxDecoration
                  child: Text(
                    'Total keseluruhan: $total',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.accentColor,
                    ), // TextStyle
                  ), // Text
                ), // Container
                const SizedBox(height: 24),
                Text(
                  'Data',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ), // TextStyle
                ), // Text
                const SizedBox(height: 12),
                _buildMenuItem(
                  context,
                  'Mahasiswa',
                  provider.mahasiswa,
                  Icons.school_outlined,
                  provider.tambahMahasiswa,
                ),
                const SizedBox(height: 10),
                _buildMenuItem(
                  context,
                  'Dosen',
                  provider.dosen,
                  Icons.person_outline_rounded,
                  provider.tambahDosen,
                ),
                const SizedBox(height: 10),
                _buildMenuItem(
                  context,
                  'Mata Kuliah',
                  provider.matakuliah,
                  Icons.book_outlined,
                  provider.tambahMatakuliah,
                ),
              ],
            ), // Column
          ); // SingleChildScrollView
        }, // builder
      ), // Consumer
    ); // Scaffold
  }

  Widget _buildMenuItem(
    BuildContext context,
    String title,
    int count,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).colorScheme.outline),
          ), // BoxDecoration
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ), // BoxDecoration
                child: Icon(icon, size: 20, color: AppTheme.accentColor),
              ), // Container
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ), // TextStyle
                ), // Text
              ), // Expanded
              Text(
                '$count',
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                  letterSpacing: -0.3,
                ), // TextStyle
              ), // Text
              const SizedBox(width: 12),
              const Icon(
                Icons.add_rounded,
                size: 20,
                color: AppTheme.accentColor,
              ), // Icon
            ],
          ), // Row
        ), // Container
      ), // InkWell
    ); // Material
  }
}
